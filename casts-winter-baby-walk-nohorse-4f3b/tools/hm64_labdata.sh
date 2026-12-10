set -uo pipefail
LABDATA_REV="2026-12-07a"
MODE="${1:-}"
ARGS_KEEP="${1:-}"
HM="$HOME/Documents/hm64"
TOOLS="$HM/tools"
DL="$HOME/Downloads"
DATA="${HM64_LABDATA_DIR:-$HM/lab-data}"
BRANCH="lab-data"
URL_DEFAULT="git@github.com:Nillows/HM64-RNG-Manipulations.git"
SSHKEY="$HOME/.ssh/hm64_github_ed25519"
MAXMB="${HM64_LABDATA_MAX_MB:-600}"
BUSYMODE="${HM64_LABDATA_BUSY:-finished}"
POLL="${HM64_LABDATA_POLL_S:-60}"
SETTLE="${HM64_LABDATA_SETTLE_S:-120}"
export GIT_TERMINAL_PROMPT=0
say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP (lab data): %s\n' "$*"; exit 1; }
sha_of() { shasum -a 256 "$1" | awk '{print $1}'; }
size_of() { wc -c < "$1" | tr -d ' '; }
mt() { if [ "$(uname)" = Darwin ]; then stat -f %m "$1" 2>/dev/null || echo 0; else stat -c %Y "$1" 2>/dev/null || echo 0; fi; }
canon() { basename "$1" | sed -E -e 's/ ?\([0-9]+\)\.zip$/.zip/' -e 's/ [0-9]+\.zip$/.zip/'; }
zsig() { unzip -v "$1" 2>/dev/null </dev/null | awk 'NF >= 8 && $7 ~ /^[0-9a-fA-F]+$/ && length($7) == 8 { n = $8; for (i = 9; i <= NF; i++) n = n " " $i; print $1, $7, n }' | LC_ALL=C sort; }
same_inside() {   # same_inside A B: two zips with the same files inside (names, sizes, CRCs), e.g. one zipped again
  zsa=$(zsig "$1"); zsb=$(zsig "$2")
  [ -n "$zsa" ] && [ "$zsa" = "$zsb" ]
}
is_prefix() {   # is_prefix A B: A is shorter than B and B starts with all of A (a log that has grown since)
  pa=$(size_of "$1"); pb=$(size_of "$2")
  [ "$pa" -lt "$pb" ] && head -c "$pa" "$2" | cmp -s - "$1"
}
TMPW="$DATA.tmp.$$"
LOCKD="$DATA.lock"
LOCKED=no
CONFL=""
NOTED=""
tidy_exit() {
  rm -rf "$TMPW"
  if [ "$LOCKED" = yes ] && [ "$(cat "$LOCKD/pid" 2>/dev/null || true)" = "$$" ]; then rm -rf "$LOCKD"; fi
}
trap tidy_exit EXIT
trap 'exit 130' INT TERM HUP
lock_take() {   # one lab-data upload at a time on this machine (a runner's last step, auto_plan and a release can meet)
  w=0; maxw=$(( ${HM64_LABDATA_LOCK_WAIT_MIN:-60} * 60 ))
  mkdir -p "$(dirname "$LOCKD")"
  while :; do
    if mkdir "$LOCKD" 2>/dev/null; then
      echo "$$" > "$LOCKD/pid"; date '+%Y-%m-%d %H:%M:%S' > "$LOCKD/since"; LOCKED=yes
      [ "$w" -eq 0 ] || echo "  the other upload has finished: going on"
      return 0
    fi
    op=$(cat "$LOCKD/pid" 2>/dev/null || true)
    if [ "$op" = "$$" ]; then LOCKED=yes; return 0; fi
    if [ -z "$op" ]; then
      if [ $(( $(date +%s) - $(mt "$LOCKD") )) -gt 60 ]; then rm -rf "$LOCKD"; continue; fi
    else
      cmdl=$(ps -p "$op" -o command= 2>/dev/null || true)
      if [ "${cmdl#*hm64_labdata}" = "$cmdl" ]; then
        echo "  an earlier lab-data upload (process $op) ended without tidying up: taking over"
        if [ "$(cat "$LOCKD/pid" 2>/dev/null || true)" = "$op" ]; then rm -rf "$LOCKD"; fi
        continue
      fi
    fi
    since=$(cat "$LOCKD/since" 2>/dev/null || echo '?')
    [ "$w" -lt "$maxw" ] || die "another lab-data upload on this machine (process ${op:-?}, since $since) is still going after $((maxw / 60)) min. Nothing was changed. Run this again when it has finished (if no upload is going, remove the folder $LOCKD)."
    [ "$w" -gt 0 ] || echo "  another lab-data upload on this machine is going (process ${op:-?}, since $since): waiting for it to finish"
    sleep 10; w=$((w + 10))
  done
}
tidy_leftovers() {   # an upload that was cut off leaves copied files behind: set them aside (step 3 collects them again)
  git rev-parse -q --verify HEAD >/dev/null 2>&1 || return 0
  if [ -f .git/index.lock ] && [ $(( $(date +%s) - $(mt .git/index.lock) )) -gt 300 ]; then rm -f .git/index.lock; echo "  removed git's lock file left by an upload that was cut off"; fi
  git checkout -q HEAD -- README.md MANIFEST.txt 2>/dev/null || true
  MODF=$(git diff --name-only HEAD 2>/dev/null | grep -v -e '^README.md$' -e '^MANIFEST.txt$' || true)
  UNTR=$(git ls-files --others --exclude-standard 2>/dev/null | grep -v -e '\.DS_Store$' || true)
  [ -n "$MODF$UNTR" ] || return 0
  LO="$DATA.leftover-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$LO"
  printf '%s\n%s\n' "$MODF" "$UNTR" | grep -v '^$' > "$LO/.list" || true
  while IFS= read -r f <&3; do
    if [ -f "$f" ]; then mkdir -p "$LO/$(dirname "$f")"; cp -p "$f" "$LO/$f" || die "could not set $f aside in $LO. Nothing was changed."; fi
  done 3< "$LO/.list"
  git reset -q --hard HEAD || die "could not tidy $DATA (its leftovers are in $LO)"
  printf '%s\n' "$UNTR" | grep -v '^$' | while IFS= read -r f; do rm -f "$f"; done
  echo "  $(wc -l < "$LO/.list" | tr -d ' ') file(s) left by an upload that did not finish were moved to $LO (they are collected again from runs/ and Downloads below)"
}
unit_ls() {   # unit_ls REV FILE: git's lines (mode type hash<TAB>path) for FILE, or for its parts FILE.part-aa ...
  d=$(dirname "$2")
  if [ "$d" = . ]; then git ls-tree --full-name "$1"; else git ls-tree --full-name "$1" -- "$d/"; fi 2>/dev/null | awk -F'\t' -v u="$2" '$2 == u || (length($2) == length(u) + 8 && substr($2, 1, length(u) + 6) == u ".part-")'
}
unit_get() {   # unit_get REV FILE OUT: the whole file as it is in REV (parts joined)
  unit_ls "$1" "$2" > "$3.ls"
  if awk -F'\t' -v u="$2" '$2 == u { f = 1 } END { exit !f }' "$3.ls"; then
    git cat-file blob "$(awk -F'\t' -v u="$2" '$2 == u { split($1, a, " "); print a[3] }' "$3.ls")" > "$3"
  else
    awk -F'\t' '{ split($1, a, " "); print a[3] }' "$3.ls" | while IFS= read -r h; do git cat-file blob "$h"; done > "$3"
  fi
}
put_ours() {   # put_ours FILE: this machine's copy (as committed here, parts included) into the folder
  rm -f "$1" "$1".part-??
  unit_ls "$OURS" "$1" > "$J/put"
  while IFS="$(printf '\t')" read -r meta p <&4; do
    h=$(printf '%s\n' "$meta" | awk '{ print $3 }')
    mkdir -p "$(dirname "$p")"
    git cat-file blob "$h" > "$p" || die "could not write $p (this machine's commits are kept as branch $BK in $DATA)"
  done 4< "$J/put"
}
noted_before() {   # noted_before DST SRC: SRC is on GitHub already as DST.replaced-* (two different copies noted at a join)
  for r in "$1".replaced-*; do
    [ -f "$r" ] || continue
    if [ "${r%.part-aa}" != "$r" ]; then mkdir -p "$TMPW"; cat "${r%.part-aa}".part-* > "$TMPW/noted"; r2="$TMPW/noted"
    elif [ "${r%.part-??}" != "$r" ]; then continue
    else r2="$r"; fi
    if cmp -s "$2" "$r2" || { [ "${1%.zip}" != "$1" ] && same_inside "$2" "$r2"; }; then rm -f "$TMPW/noted"; NOTED="$NOTED ${1#$DATA/}"; return 0; fi
  done
  rm -f "$TMPW/noted"
  return 1
}
join_github() {   # join_github N M: this machine has N commits GitHub lacks, GitHub has M this machine lacks
  BASE=$(git merge-base HEAD FETCH_HEAD 2>/dev/null || true)
  [ -n "$BASE" ] || die "$DATA and GitHub's $BRANCH share no history. Sort that out by hand; nothing was changed."
  OURS=$(git rev-parse HEAD); THEIRS=$(git rev-parse FETCH_HEAD)
  J="$TMPW/join"; rm -rf "$J"; mkdir -p "$J"
  git diff --no-renames --name-status "$BASE" "$OURS" > "$J/st" || die "git diff failed in $DATA. Nothing was changed."
  BAD=$(awk -F'\t' '$1 !~ /^[AMD]$/ { print $2 }' "$J/st" | head -n 3 | tr '\n' ' ')
  [ -z "$BAD" ] || die "$DATA has changes git calls neither new, changed nor removed ($BAD): not joined automatically. Nothing was changed."
  awk -F'\t' '{ print $2 }' "$J/st" | grep -v -e '^README.md$' -e '^MANIFEST.txt$' | sed -E 's/\.part-[a-z][a-z]$//' | LC_ALL=C sort -u > "$J/units" || true
  TS=$(date +%Y%m%d-%H%M%S)
  : > "$J/plan"
  while IFS= read -r u <&3; do
    [ -n "$u" ] || continue
    s_b=$(unit_ls "$BASE" "$u"); s_o=$(unit_ls "$OURS" "$u"); s_t=$(unit_ls "$THEIRS" "$u")
    if [ "$s_o" = "$s_t" ]; then act=same
    elif [ -z "$s_o" ]; then die "$DATA removed $u, which is on GitHub: not joined automatically. Nothing was changed."
    elif [ "$s_t" = "$s_b" ] || [ -z "$s_t" ]; then act=ours
    else
      unit_get "$OURS" "$u" "$J/o"; unit_get "$THEIRS" "$u" "$J/t"
      if cmp -s "$J/o" "$J/t"; then act=same
      elif [ "${u%.zip}" != "$u" ]; then
        if same_inside "$J/o" "$J/t"; then act=zipsame; else act=both; fi
      elif is_prefix "$J/t" "$J/o"; then act=ourslonger
      elif is_prefix "$J/o" "$J/t"; then act=theirslonger
      else act=both; fi
      rm -f "$J/o" "$J/t" "$J/o.ls" "$J/t.ls"
    fi
    printf '%s\t%s\n' "$act" "$u" >> "$J/plan"
  done 3< "$J/units"
  BK="before-join-$TS"
  git branch -f "$BK" "$OURS" || die "could not keep this machine's commits as branch $BK. Nothing was changed."
  git reset -q --hard "$THEIRS" || die "could not take GitHub's $BRANCH (this machine's commits are kept as branch $BK in $DATA)"
  NK=0; NS=0; NZ=0; NL=0; NG=0; NC=0
  while IFS="$(printf '\t')" read -r act u <&3; do
    if [ "$act" = both ]; then
      unit_ls "$THEIRS" "$u" | awk -F'\t' '{ print $2 }' > "$J/mv"
      while IFS= read -r p <&4; do
        if [ "${p%.part-??}" != "$p" ]; then q="${p%.part-??}.replaced-$TS.${p##*.}"; else q="$p.replaced-$TS"; fi
        mv "$p" "$q" || die "could not keep GitHub's $p as $q (this machine's commits are kept as branch $BK in $DATA)"
      done 4< "$J/mv"
      put_ours "$u"; NC=$((NC + 1)); CONFL="$CONFL $u"
      echo "    BOTH KEPT: $u differs on GitHub and on this machine (not a re-zip, not a longer log): this machine's copy is $u, GitHub's is now $u.replaced-$TS"
    elif [ "$act" = ours ]; then put_ours "$u"; NK=$((NK + 1))
    elif [ "$act" = ourslonger ]; then put_ours "$u"; NL=$((NL + 1))
    elif [ "$act" = same ]; then NS=$((NS + 1))
    elif [ "$act" = zipsame ]; then NZ=$((NZ + 1))
    elif [ "$act" = theirslonger ]; then NG=$((NG + 1)); fi
  done 3< "$J/plan"
  echo "  another machine uploaded meanwhile: took its $2 commit(s) from GitHub (this machine's $1 commit(s) are kept as branch $BK in $DATA)"
  echo "    this machine's new or changed files: $NK kept, $NS already the same on GitHub, $NZ zip(s) with the same files inside as GitHub's (GitHub's kept), $NL log(s) longer here (this machine's kept), $NG log(s) longer on GitHub (GitHub's kept), $NC different on both sides (both kept)"
  rm -rf "$J"
}
lab_busy() {
  LOCKS=$(find "$HM/runs" -maxdepth 3 -name .running 2>/dev/null | sed "s#^$HM/##" | tr '\n' ' ')
  CONT=0
  if command -v docker >/dev/null 2>&1; then CONT=$(docker ps --format '{{.Image}}' 2>/dev/null | grep -c 'hm64-' || true); fi
  [ -n "${LOCKS// /}" ] || [ "${CONT:-0}" -gt 0 ]
}
case "$MODE" in ""|wait|fetch) ;; *) die "usage: hm64_labdata.sh [wait|fetch]   (wait = hold on until the lab run has ended, then upload; fetch = only bring lab-data here, upload nothing)" ;; esac

MAP_DEFAULT='sunny-no-horse|hm64-dogwatch-beach-lineup2-52cfd712*.zip|0|one
sunny-no-horse|hm64-fullday-d90-*.zip|0|each
sunny-no-horse|hm64-fullday-d110-*.zip|0|each
sunny-no-horse|hm64-fullday-d140c90-*.zip|0|each
sunny-no-horse|hm64-fullday-d170c120-*.zip|0|each
sunny-horse|hm64-dogwatch-beach-lineup2-horse-b0f2a284.zip|1|each
sunny-horse|hm64-fullday-horse-d90.zip|1|each
sunny-horse|hm64-fullday-horse-d140c90.zip|1|each
sunny-horse|hm64-fullday-horse-d170c120.zip|1|each
sunny-horse|run-horse120-*.log|0|each
rainy-horse|hm64-dogwatch-rain-lineup2-horse-287c11a6.zip|1|each
rainy-horse|hm64-fullday-rain-horse-d90.zip|1|each
rainy-horse|hm64-fullday-rain-horse-d140c90.zip|1|each
rainy-horse|hm64-fullday-rain-horse-d170c120.zip|1|each
rainy-no-horse|hm64-dogwatch-rain-lineup2-nohorse-8e972d75.zip|1|each
rainy-no-horse|hm64-fullday-rain-nohorse-d90.zip|1|each
rainy-no-horse|hm64-fullday-rain-nohorse-d140c90.zip|1|each
rainy-no-horse|hm64-fullday-rain-nohorse-d170c120.zip|1|each
rainy-no-horse|run-rain120-*.log|0|each
married-sunny|hm64-dogwatch-married-lineup2-sunny-237e3d1d.zip|1|each
married-sunny|hm64-fullday-married-sunny-d90.zip|1|each
married-sunny|hm64-fullday-married-sunny-d140c90.zip|1|each
married-sunny|hm64-fullday-married-sunny-d170c120.zip|1|each
married-sunny|run-married120-*.log|0|each
married-rainy|hm64-dogwatch-married-lineup2-rainy-62991249.zip|1|each
married-rainy|hm64-fullday-married-rainy-d90.zip|0|each
married-rainy|hm64-fullday-married-rainy-d140c90.zip|0|each
married-rainy|hm64-fullday-married-rainy-d170c120.zip|0|each
married-sunny|hm64-fullday-married-sunny-d90@*.zip|0|each
married-sunny|hm64-fullday-married-sunny-d140c90@*.zip|0|each
married-sunny|hm64-fullday-married-sunny-d170c120@*.zip|0|each
married-rainy|hm64-fullday-married-rainy-d90@*.zip|0|each
married-rainy|hm64-fullday-married-rainy-d140c90@*.zip|0|each
married-rainy|hm64-fullday-married-rainy-d170c120@*.zip|0|each
spots-rainy-no-horse|hm64-spots-rain-lineup2-nohorse-8e972d75.zip|0|each
spots-rainy-no-horse|run-spots-*.log|0|each
spots-rainy-horse|hm64-spots-rain-lineup2-horse-287c11a6.zip|0|each
spots-rainy-no-horse|hm64-zones-rain-lineup2-nohorse-8e972d75.zip|0|each
spots-rainy-no-horse|run-zones-*.log|0|each
spots-rainy-horse|hm64-zones-rain-lineup2-horse-287c11a6.zip|0|each
spots-rainy-no-horse|hm64-zones-rain-lineup2-nohorse-8e972d75@*.zip|0|each
spots-rainy-horse|hm64-zones-rain-lineup2-horse-287c11a6@*.zip|0|each
spots-rainy-no-horse|hm64-gaps-rain-lineup2-nohorse-8e972d75@*.zip|0|each
spots-rainy-horse|hm64-gaps-rain-lineup2-horse-287c11a6@*.zip|0|each
sunny-no-horse|hm64-gaps-beach-lineup2-52cfd712@*.zip|0|each
sunny-horse|hm64-gaps-beach-lineup2-horse-b0f2a284@*.zip|0|each
spots-rainy-no-horse|run-gaps-*.log|0|each
sunny-no-horse|run-sunspots-*.log|0|each
sunny-no-horse|hm64-nutgaps-beach-lineup2-52cfd712@*.zip|0|each
sunny-horse|hm64-nutgaps-beach-lineup2-horse-b0f2a284@*.zip|0|each
married-sunny|hm64-gaps-married-lineup2-sunny-237e3d1d@*.zip|0|each
married-rainy|hm64-gaps-married-lineup2-rainy-62991249@*.zip|0|each
married-sunny|run-marzones-*.log|0|each
married-horse-sunny|hm64-dogwatch-married-horse-lineup2-sunny-0f33f322.zip|0|each
married-horse-rainy|hm64-dogwatch-married-horse-lineup2-rainy-8cbe43a5.zip|0|each
married-horse-sunny|hm64-fullday-marhorse-sunny-d90@*.zip|0|each
married-horse-sunny|hm64-fullday-marhorse-sunny-d140c90@*.zip|0|each
married-horse-sunny|hm64-fullday-marhorse-sunny-d170c120@*.zip|0|each
married-horse-rainy|hm64-fullday-marhorse-rainy-d90@*.zip|0|each
married-horse-rainy|hm64-fullday-marhorse-rainy-d140c90@*.zip|0|each
married-horse-rainy|hm64-fullday-marhorse-rainy-d170c120@*.zip|0|each
married-horse-sunny|run-marhorse120-*.log|0|each
sunny-no-horse|run-nutgaps-*.log|0|each'
if [ -f "$TOOLS/labdata_map.txt" ]; then MAP=$(grep -v '^[[:space:]]*$' "$TOOLS/labdata_map.txt"); MAPSRC="$TOOLS/labdata_map.txt"; else MAP="$MAP_DEFAULT"; MAPSRC="built in"; fi
for CM in "$HM"/pool/campaigns/*/labdata_map.txt; do
  [ -f "$CM" ] || continue
  MAP="$MAP
$(grep -v '^[[:space:]]*$' "$CM")"; MAPSRC="$MAPSRC + campaigns"
done
MAP=$(printf '%s\n' "$MAP" | awk '!seen[$0]++')

say "lab data 1/5  is a lab run going? (lab-data script $LABDATA_REV)"
BUSY=no
if lab_busy; then
  BUSY=yes
  echo "  a lab run is going (${LOCKS:-no lock file}; ${CONT:-0} hm64 container(s))"
  if [ "$MODE" = wait ]; then
    if command -v caffeinate >/dev/null 2>&1; then caffeinate -i -w $$ & fi
    echo "  waiting for it to end (checked every $POLL s; leave this window open) ..."
    n=0
    while :; do
      while lab_busy; do
        sleep "$POLL"; n=$((n + 1))
        if [ $((n % 15)) -eq 0 ]; then echo "  still running at $(date '+%a %H:%M') (${LOCKS:-containers only})"; fi
      done
      echo "  no lab run at $(date '+%a %H:%M'); letting the last files settle for $SETTLE s, then checking once more"
      sleep "$SETTLE"
      if lab_busy; then echo "  a lab stage started again (${LOCKS:-containers}): waiting on"; else break; fi
    done
    BUSY=no
    echo "  the lab run has ended"
  elif [ "$BUSYMODE" = skip ]; then
    echo "  HM64_LABDATA_BUSY=skip: nothing is collected or uploaded while a run is going. Run this again when it is done."
    exit 0
  else
    echo "  only finished, complete files are uploaded now; run this again (or with: wait) for the rest"
  fi
else
  echo "  no lab run is going"
fi

lock_take
say "lab data 2/5  the $BRANCH branch (your site clone and its main branch are not touched)"
MAINREPO=""
if [ -f "$TOOLS/repo_path.txt" ]; then MAINREPO=$(cat "$TOOLS/repo_path.txt"); fi
URL=""
if [ -n "$MAINREPO" ] && [ -d "$MAINREPO/.git" ]; then URL=$(git -C "$MAINREPO" remote get-url origin 2>/dev/null || true); fi
[ -n "$URL" ] || URL="$URL_DEFAULT"
case "$URL" in https://github.com/*) URL="git@github.com:$(printf '%s' "$URL" | sed -E -e 's#^https://github.com/##' -e 's#\.git$##').git" ;; esac
if [ -f "$SSHKEY" ]; then export GIT_SSH_COMMAND="ssh -i '$SSHKEY' -o IdentitiesOnly=yes"; echo "  push access: the release SSH key ($SSHKEY)"; else echo "  push access: this Mac's usual SSH keys (no $SSHKEY)"; fi
REMOTE_HEAD=""
t=0
while :; do
  if REMOTE_HEAD=$(git ls-remote --heads "$URL" "$BRANCH" 2>/tmp/hm64_labdata_err.$$ | awk '{print $1}'); then rm -f /tmp/hm64_labdata_err.$$; break; fi
  t=$((t + 1))
  if [ "$t" -ge 3 ]; then E=$(grep -v '^$' /tmp/hm64_labdata_err.$$ | head -n 1); rm -f /tmp/hm64_labdata_err.$$; die "GitHub cannot be read ($E). Nothing was changed. Check the internet connection and run the same command again."; fi
  sleep 5
done
if [ -e "$DATA" ] && [ ! -d "$DATA/.git" ]; then die "$DATA exists but is not a git folder. Move it away and run the same command again."; fi
if [ -d "$DATA/.git" ]; then
  cd "$DATA" || die "cannot enter $DATA"
  CUR=$(git symbolic-ref --short HEAD 2>/dev/null || true)
  [ "$CUR" = "$BRANCH" ] || die "$DATA is on branch '${CUR:-none}', not $BRANCH. Nothing was changed."
  if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$URL"; else git remote add origin "$URL"; fi
  tidy_leftovers
  if [ -n "$REMOTE_HEAD" ]; then
    git fetch -q origin "$BRANCH" || die "git fetch of $BRANCH failed. Nothing was changed."
    if git rev-parse -q --verify HEAD >/dev/null 2>&1; then
      set -- $(git rev-list --left-right --count "HEAD...FETCH_HEAD")
      if [ "$1" -gt 0 ] && [ "$2" -gt 0 ]; then
        join_github "$1" "$2"
        set -- 0 0
      fi
      if [ "$2" -gt 0 ]; then git merge -q --ff-only FETCH_HEAD || die "could not fast-forward $DATA (local edits in the way?)"; echo "  pulled $2 commit(s) from GitHub"; fi
    else
      git reset -q --hard FETCH_HEAD || die "could not take GitHub's $BRANCH into the empty $DATA"
    fi
  fi
  echo "  $DATA (branch $BRANCH, GitHub has ${REMOTE_HEAD:-no such branch yet})"
elif [ -n "$REMOTE_HEAD" ]; then
  echo "  no local copy yet: fetching GitHub's $BRANCH into $DATA"
  git clone -q --branch "$BRANCH" --single-branch "$URL" "$DATA" || die "git clone of $BRANCH failed. Nothing was changed."
  cd "$DATA" || die "cannot enter $DATA"
else
  echo "  $BRANCH does not exist yet: starting it in $DATA (no history shared with main)"
  mkdir -p "$DATA" && cd "$DATA" || die "cannot make $DATA"
  git init -q . && git symbolic-ref HEAD "refs/heads/$BRANCH" && git remote add origin "$URL" || die "git init failed in $DATA"
fi
if [ -n "${GIT_SSH_COMMAND:-}" ]; then git config core.sshCommand "$GIT_SSH_COMMAND"; fi
if [ "$MODE" = fetch ]; then   # 2026-12-07a: the job board's bag steps only READ lab-data (seconds; nothing uploaded)
  echo "  fetched: $DATA = GitHub's $BRANCH$( [ "$(git rev-parse HEAD 2>/dev/null)" = "$(git rev-parse FETCH_HEAD 2>/dev/null)" ] || echo " + this machine's commits not uploaded yet")"
  exit 0
fi

[ "${HM64_LABDATA_TEST_SLEEP_S:-0}" = 0 ] || sleep "$HM64_LABDATA_TEST_SLEEP_S"   # sandbox only: a slow machine's pass
say "lab data 3/5  looking for results in $HM/runs and $DL (table: $MAPSRC; newest copy of each file)"
NOW=$(date +%s)
# 2026-12-07a: each candidate's canonical name is worked out once here (it was worked out again for every table line x
#   every file: hundreds of thousands of basename / sed processes per pass, 10-60 min on the helpers)
CAND=$( { find "$HM/runs" -maxdepth 4 -type f \( -name 'hm64-*.zip' -o -name 'run-*.log' \) 2>/dev/null; find "$DL" -maxdepth 1 -type f -name 'hm64-*.zip' 2>/dev/null; } | while IFS= read -r f; do printf '%s\t%s\t%s\n' "$(mt "$f")" "$(canon "$f")" "$f"; done | sort -rn )
MISSING=""
NOTYET=""
REFUSED=""
BIG=""
NEW=0
SAME=0
SAMEIN=0
MATCHED="|"
LONGER=0
REPL=""
take() {
  folder="$1"; b="$2"; src="$3"; m="$4"
  dst="$DATA/$folder/$b"
  if [ -f "$dst" ] && [ "$(size_of "$src")" = "$(size_of "$dst")" ] && cmp -s "$src" "$dst"; then SAME=$((SAME + 1)); return 0; fi   # 2026-12-07a
  case "$b" in
    *.zip)
      age=$((NOW - m))
      if [ "$BUSY" = yes ] && [ "$age" -lt "$SETTLE" ]; then NOTYET="$NOTYET $folder/$b"; echo "  not finished yet (changed $age s ago), left for next time: $folder/$b"; return 0; fi
      if ! unzip -tq "$src" >/dev/null 2>&1 </dev/null; then NOTYET="$NOTYET $folder/$b"; echo "  not a complete zip (still being written, or damaged), left out: $src"; return 0; fi
      bad=$(unzip -Z1 "$src" 2>/dev/null </dev/null | grep -i -E '\.(z64|n64|v64|saveram|sra|eep|fla|mpk|st|state)$' | head -n 2 | tr '\n' ' ')
      if [ -n "$bad" ]; then REFUSED="$REFUSED $folder/$b"; echo "  REFUSED (holds a ROM / save / savestate: $bad): $src"; return 0; fi ;;
  esac
  mkdir -p "$DATA/$folder"
  sz=$(size_of "$src")
  if [ "$sz" -gt 99614720 ]; then
    if ls "$dst".part-* >/dev/null 2>&1 && cat "$dst".part-* | cmp -s - "$src"; then SAME=$((SAME + 1)); return 0; fi
    if ls "$dst".part-* >/dev/null 2>&1; then
      mkdir -p "$TMPW"; tmpz="$TMPW/cmp.zip"; cat "$dst".part-* > "$tmpz"
      if same_inside "$src" "$tmpz"; then rm -f "$tmpz"; SAME=$((SAME + 1)); SAMEIN=$((SAMEIN + 1)); return 0; fi
      rm -f "$tmpz"
    fi
    if ls "$dst".part-* >/dev/null 2>&1 && noted_before "$dst" "$src"; then SAME=$((SAME + 1)); return 0; fi
    if [ -f "$dst" ] || ls "$dst".part-* >/dev/null 2>&1; then REPL="$REPL $folder/$b"; fi
    rm -f "$dst" "$dst".part-*
    split -b 90m "$src" "$dst.part-" || die "could not split $src"
    BIG="$BIG $folder/$b"
  else
    if [ -f "$dst" ] && cmp -s "$src" "$dst"; then SAME=$((SAME + 1)); return 0; fi
    if [ -f "$dst" ] && same_inside "$src" "$dst"; then SAME=$((SAME + 1)); SAMEIN=$((SAMEIN + 1)); return 0; fi
    if [ "${b%.zip}" = "$b" ] && [ -f "$dst" ] && is_prefix "$src" "$dst"; then SAME=$((SAME + 1)); LONGER=$((LONGER + 1)); return 0; fi
    if [ -f "$dst" ] && noted_before "$dst" "$src"; then SAME=$((SAME + 1)); return 0; fi
    if [ -f "$dst" ] && ! is_prefix "$dst" "$src"; then REPL="$REPL $folder/$b"; fi
    rm -f "$dst".part-*
    cp "$src" "$dst" || die "could not copy $src"
  fi
  NEW=$((NEW + 1))
  echo "  + $folder/$b ($((sz / 1048576)) MB)   <- $src"
}
while IFS='|' read -r folder pat need how; do
  [ -n "$folder" ] || continue
  seen="|"; n=0
  while IFS=$'\t' read -r m b f; do
    [ -n "$f" ] || continue
    case "$b" in $pat) ;; *) continue ;; esac
    MATCHED="$MATCHED$b|"
    case "$seen" in *"|$b|"*) continue ;; esac
    seen="$seen$b|"
    take "$folder" "$b" "$f" "$m"
    n=$((n + 1))
    if [ "$how" = one ]; then break; fi
  done <<LIST
$CAND
LIST
  if [ "$n" -eq 0 ] && [ "$need" = 1 ]; then
    if ! ls "$DATA/$folder"/$pat >/dev/null 2>&1 && ! ls "$DATA/$folder"/$pat.part-aa >/dev/null 2>&1; then MISSING="$MISSING $folder/$pat"; echo "  not on this Mac yet: $folder/$pat"; fi
  fi
done <<MAPEND
$MAP
MAPEND
echo "  $NEW new or changed, $SAME already up to date$( [ "$SAMEIN" -gt 0 ] && echo " ($SAMEIN of them: same files inside as the copy on GitHub, only zipped again - not uploaded again)" )$( [ "$LONGER" -gt 0 ] && echo " ($LONGER log(s): GitHub has a longer copy of the same log - kept)" )"
list_unmapped() {
  while IFS=$'\t' read -r m b f; do
    [ -n "$f" ] || continue
    if [ "${f#$HM/runs/}" = "$f" ]; then continue; fi
    if [ "${b#hm64-dogwatch-}" = "$b" ] && [ "${b#hm64-fullday-}" = "$b" ]; then continue; fi
    if [ "${b%.zip}" = "$b" ]; then continue; fi
    if [ "${MATCHED#*|$b|}" != "$MATCHED" ]; then continue; fi
    printf '%s\n' "$b"
  done
}
UNMAPPED=$(printf '%s\n' "$CAND" | list_unmapped | sort -u)
if [ -n "$UNMAPPED" ]; then
  echo "  result zips in runs/ that are not in the table (NOT uploaded; tell Claude if they should be): $(printf '%s\n' "$UNMAPPED" | wc -l | tr -d ' ')"
  printf '%s\n' "$UNMAPPED" | head -n 12 | sed 's/^/    /'
fi

say "lab data 4/5  README.md + MANIFEST.txt"
{
  echo "HM64 raw lab results: sha256, bytes, file"
  find . -path ./.git -prune -o -type f ! -name MANIFEST.txt ! -name README.md ! -name .DS_Store -print | sed 's#^\./##' | LC_ALL=C sort | while IFS= read -r f; do printf '%s  %11s  %s\n' "$(sha_of "$f")" "$(size_of "$f")" "$f"; done
} > MANIFEST.txt
H1='#'
cat > README.md <<README_END
$H1 HM64 lab data (branch \`$BRANCH\`)

Raw results of the Power Nut lab runs on Thomas's Mac, for rebuilding and re-verifying the tool's data
(route tables, cast packs). Not part of the website: GitHub Pages serves the \`main\` branch only.
No ROM, saves or savestates in any file. sha256 of every file: \`MANIFEST.txt\`.
Kept up to date by \`~/Documents/hm64/tools/hm64_labdata.sh\` ($LABDATA_REV), which every release runs.

| folder | run | save |
|---|---|---|
| sunny-no-horse | dog-watch + full-day d90 / d110 / d140c90 / d170c120 (2026-11-16 to 22) | beach-lineup2 52cfd712 |
| sunny-horse | horse120 (2026-11-23) | beach-lineup2-horse b0f2a284 |
| rainy-horse, rainy-no-horse | rain120 (2026-11-23/24; its log is in rainy-no-horse) | beach-lineup2-horse-rainy 287c11a6, beach-lineup2-nohorse-rainy 8e972d75 |
| married-sunny, married-rainy | married120 (2026-11-25; its log is in married-sunny) | married no horse, sunny moved to spring 9 237e3d1d, rainy 62991249 |
| spots-rainy-no-horse, spots-rainy-horse | pier spots (2026-11-25; \`hm64-spots-<label>.zip\`: every line from every pier spot, the recorded casts from three other spots; \`hm64-gaps-<label>@<machine>.zip\`: the gap campaign of 2026-11-26 (lines never cast away from the north zone, Nuts after the measured part, casts held to 170 s, per-frame traces); \`hm64-zones-<label>.zip\`: the casts that can differ, from the middle and south camera zones; logs in spots-rainy-no-horse) | the two rainy saves |

Per save: \`hm64-dogwatch-<label>.zip\` (dog lines, traces, Lucky Timer cast tables) and
\`hm64-fullday-<tag>-{d90,d140c90,d170c120}.zip\` (the dog after the cast: casts 0.1-40 s held to 90 s, 40-90 s to
140 s, 80-120 s to 170 s), plus the run's log. A file named \`*.part-aa\`, \`*.part-ab\` ... was over 95 MB:
\`cat name.part-* > name\`.
A file named \`<name>.replaced-<date>-<time>\` (or \`<name>.replaced-<date>-<time>.part-aa\` ...) is the copy GitHub had
when two machines uploaded the same file at the same moment with different content: \`<name>\` is the later upload,
both are kept so they can be compared.

Get only this branch:

    git clone --depth 1 --branch $BRANCH --single-branch https://github.com/Nillows/HM64-RNG-Manipulations.git hm64-lab-data

Then check: \`cd hm64-lab-data && shasum -a 256 -c <(awk 'NR>1 {print \$1"  "\$3}' MANIFEST.txt)\`

Last update: $(date '+%Y-%m-%d').
Not on the Mac at the last update:${MISSING:- nothing missing}
Left out as unfinished at the last update:${NOTYET:- none}
$( [ "$BUSY" = yes ] && echo "A lab run was still going at the last update: its unfinished files are not here yet." || echo "No lab run was going at the last update." )
README_END
echo "  $(($(wc -l < MANIFEST.txt) - 1)) files listed"

say "lab data 5/5  commit and push to GitHub (branch $BRANCH only)"
git add -A . || die "git add failed in $DATA"
ADDMB=$(git diff --cached --name-only --diff-filter=AM | while IFS= read -r f; do [ -f "$f" ] && size_of "$f"; done | awk '{s += $1} END {print int(s / 1048576)}')
if [ "${ADDMB:-0}" -gt "$MAXMB" ]; then
  git reset -q
  die "this upload would add $ADDMB MB, more than the $MAXMB MB safety limit. Nothing was committed or pushed. If that amount is right, run the same command with HM64_LABDATA_MAX_MB=$((ADDMB + 100)) in front."
fi
if [ -z "$(git diff --cached --name-only | grep -v '^README.md$' || true)" ] && git rev-parse -q --verify HEAD >/dev/null 2>&1; then
  git reset -q
  git checkout -q -- README.md 2>/dev/null || true
  echo "  nothing new to commit"
else
  WHAT=$(git diff --cached --name-only | grep -v -e '^README.md$' -e '^MANIFEST.txt$' | cut -d/ -f1 | sort -u | tr '\n' ' ')
  git diff --cached --stat | tail -n 12
  if [ -z "$(git config user.name 2>/dev/null)" ] || [ -z "$(git config user.email 2>/dev/null)" ]; then
    HN=$(hostname 2>/dev/null | tr 'A-Z' 'a-z' | sed 's/\.local$//; s/[^a-z0-9-]/-/g')
    git config user.name "hm64-lab (${HN:-lab})"
    git config user.email "hm64-lab@users.noreply.github.com"
    echo "  git had no name / e-mail on this machine: this folder now commits as hm64-lab (${HN:-lab})"
  fi
  git commit -q -m "lab data: ${WHAT:-notes }$(date +%Y-%m-%d)" || die "git commit failed in $DATA (is git's user.name / user.email set?)"
  echo "  committed $(git rev-parse --short HEAD) ($ADDMB MB of files)"
fi
if ! git rev-parse -q --verify HEAD >/dev/null 2>&1; then echo "  nothing to upload yet"; exit 0; fi
rejoin() {   # 2026-12-07a: GitHub moved on during this pass. If the other machines' new commits touch none of this
  # machine's files (they never do: each machine uploads its own zips and logs; README.md and MANIFEST.txt aside), put
  # this machine's files on top of GitHub's in seconds: GitHub's tree + this machine's added / changed / removed files,
  # MANIFEST.txt = GitHub's lines for the other files + this machine's lines for its own, README.md this machine's.
  # Otherwise (an overlap, or anything unusual) return 1: the full pass joins them as before. This machine's commit
  # stays in git's reflog; on any failure HEAD goes back to it.
  local ours theirs base n
  mkdir -p "$TMPW"
  git fetch -q origin "$BRANCH" 2>/dev/null || return 1
  ours=$(git rev-parse HEAD) && theirs=$(git rev-parse FETCH_HEAD) || return 1
  [ "$(git rev-list --count "$ours..$theirs" 2>/dev/null || echo 0)" -gt 0 ] || return 1
  base=$(git merge-base "$ours" "$theirs" 2>/dev/null) || return 1
  git diff --no-renames --name-status "$base" "$ours" > "$TMPW/rj.mine" || return 1
  git diff --no-renames --name-only "$base" "$theirs" > "$TMPW/rj.theirs" || return 1
  [ -z "$(awk -F'\t' '$1 !~ /^[AMD]$/' "$TMPW/rj.mine")" ] || return 1
  [ -n "$(git show "$ours:MANIFEST.txt" 2>/dev/null | head -n 1)" ] && [ -n "$(git show "$theirs:MANIFEST.txt" 2>/dev/null | head -n 1)" ] || return 1
  awk -F'\t' '{ print $2 }' "$TMPW/rj.mine" | grep -v -e '^README.md$' -e '^MANIFEST.txt$' | sed -E 's/\.part-[a-z][a-z]$//' | LC_ALL=C sort -u > "$TMPW/rj.mu" || true
  grep -v -e '^README.md$' -e '^MANIFEST.txt$' "$TMPW/rj.theirs" | sed -E 's/\.part-[a-z][a-z]$//' | LC_ALL=C sort -u > "$TMPW/rj.tu" || true
  n=$(LC_ALL=C comm -12 "$TMPW/rj.mu" "$TMPW/rj.tu" | wc -l | tr -d ' ')
  [ "$n" = 0 ] || { echo "  GitHub's new commits touch $n of this machine's files: the full join instead"; return 1; }
  [ -s "$TMPW/rj.mu" ] || return 1
  MSG=$(git log -1 --format=%s "$ours")
  if ! git reset -q --hard "$theirs"; then git reset -q --hard "$ours"; return 1; fi
  awk -F'\t' '$1 != "D" && $2 != "README.md" && $2 != "MANIFEST.txt" { print $2 }' "$TMPW/rj.mine" > "$TMPW/rj.put"
  awk -F'\t' '$1 == "D" && $2 != "README.md" && $2 != "MANIFEST.txt" { print $2 }' "$TMPW/rj.mine" > "$TMPW/rj.del"
  ( while IFS= read -r f; do git checkout -q "$ours" -- "$f" || exit 1; done < "$TMPW/rj.put"
    while IFS= read -r f; do git rm -q -- "$f" || exit 1; done < "$TMPW/rj.del"
    git checkout -q "$ours" -- README.md 2>/dev/null || true
    # MANIFEST lines: 64 hex, 2 spaces, the size in 11 columns, 2 spaces, the path (from column 80)
    { git show "$ours:MANIFEST.txt" | head -n 1
      { git show "$theirs:MANIFEST.txt" | tail -n +2 | awk -v L="$TMPW/rj.put" -v D="$TMPW/rj.del" 'BEGIN { while ((getline p < L) > 0) x[p] = 1; while ((getline p < D) > 0) x[p] = 1 } !(substr($0, 80) in x)'
        git show "$ours:MANIFEST.txt" | tail -n +2 | awk -v L="$TMPW/rj.put" 'BEGIN { while ((getline p < L) > 0) x[p] = 1 } (substr($0, 80) in x)'
      } | awk '{ print substr($0, 80) "\t" $0 }' | LC_ALL=C sort -t "$(printf '\t')" -k1,1 | cut -f2-
    } > MANIFEST.txt
    [ "$(awk -v L="$TMPW/rj.put" 'BEGIN { while ((getline p < L) > 0) n++; print n + 0 }')" -le "$(git show "$ours:MANIFEST.txt" | tail -n +2 | awk -v L="$TMPW/rj.put" 'BEGIN { while ((getline p < L) > 0) x[p] = 1 } (substr($0, 80) in x)' | wc -l | tr -d ' ')" ] || exit 1
    git add -A . && git commit -q -m "$MSG" ) || { echo "  the quick re-join did not work: this machine's commit is back as it was (the full join instead)"; git reset -q --hard "$ours"; return 1; }
  echo "  GitHub moved on during this upload ($(git rev-list --count "$base..$theirs") commit(s) from other machines, other files): this machine's $(wc -l < "$TMPW/rj.put" | tr -d ' ') file(s) put on top of them ($(git rev-parse --short HEAD))"
  return 0
}
R=$(git ls-remote --heads origin "$BRANCH" 2>/dev/null | awk '{print $1}')
if [ "$R" = "$(git rev-parse HEAD)" ]; then
  echo "  GitHub's $BRANCH already has everything ($(git rev-parse --short HEAD))"
else
  t=0; rj=0
  until git push -u origin "$BRANCH"; do
    if [ "$rj" -lt "${HM64_LABDATA_REJOINS:-12}" ] && rejoin; then rj=$((rj + 1)); sleep $(( RANDOM % 4 + 1 )); continue; fi   # 2026-12-07a
    t=$((t + 1))
    if [ "$t" = 1 ] && [ "${HM64_LABDATA_RETRY:-0}" -lt 3 ] && git fetch -q origin "$BRANCH" 2>/dev/null && [ "$(git rev-list --count "HEAD..FETCH_HEAD" 2>/dev/null || echo 0)" -gt 0 ]; then
      echo "  another Mac pushed first: joining its upload and trying again"
      HM64_LABDATA_RETRY=$(( ${HM64_LABDATA_RETRY:-0} + 1 )); export HM64_LABDATA_RETRY
      sleep $(( HM64_LABDATA_RETRY * 3 ))
      rm -rf "$TMPW"
      exec bash "$0" ${ARGS_KEEP:-} </dev/null
    fi
    [ "$t" -lt 3 ] || die "git push failed. The commit is safe in $DATA; run the same command again to push it."
    echo "  push failed, trying again in 5 s"; sleep 5
  done
  R=$(git ls-remote --heads origin "$BRANCH" 2>/dev/null | awk '{print $1}')
  if [ "$R" = "$(git rev-parse HEAD)" ]; then echo "  pushed: GitHub's $BRANCH = your copy ($(git rev-parse --short HEAD))"; else echo "  warning: pushed, but GitHub's $BRANCH reads '${R:-nothing}', your copy $(git rev-parse HEAD)"; fi
fi
echo
echo "LAB DATA DONE. For Claude: branch $BRANCH of Nillows/HM64-RNG-Manipulations is at $(git rev-parse --short HEAD)."
[ -z "${MISSING// /}" ] || echo "  Not on this Mac yet:$MISSING"
[ -z "${NOTYET// /}" ] || echo "  Left out as unfinished:$NOTYET"
[ -z "${REFUSED// /}" ] || echo "  REFUSED (ROM / save inside):$REFUSED"
[ -z "${BIG// /}" ] || echo "  Split into parts:$BIG"
[ -z "${CONFL// /}" ] || echo "  BOTH KEPT (two different copies, GitHub's earlier one renamed *.replaced-<date>-<time>; tell Claude):$CONFL"
[ -z "${NOTED// /}" ] || echo "  Kept GitHub's copy: this machine's different copy is already there as *.replaced-* (noted at an earlier join; tell Claude):$NOTED"
[ -z "${REPL// /}" ] || echo "  Replaced on GitHub by this machine's copy with other content (expected after a re-run; otherwise tell Claude):$REPL"
if [ "$BUSY" = yes ]; then echo "  A lab run is still going: run  bash ~/Documents/hm64/tools/hm64_release.sh labdata wait </dev/null  to upload the rest by itself when it ends."; fi
exit 0
