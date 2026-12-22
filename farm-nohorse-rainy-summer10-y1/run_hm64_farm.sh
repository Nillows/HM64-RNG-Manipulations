#!/usr/bin/env bash
# run_hm64_farm.sh (kit farm39 2026-12-22b): ONE game file's farm Power Nut table, whole, on this machine. Started by the lab
# pool's job board (hm64_pool.sh work -> run farm-<file>); the machines share the work file by file: whoever is free takes the
# next one (list farm-<file>.table on branch lab-coord, one bag), does it from the first menu press to 5 PM and uploads it.
#   what is recorded: farm/farm2_campaign.py (boot + house stages, every farm arrival, every attempt / random days)
# Exit: 0 done (here or elsewhere), 5 another machine has it, 6 the game file is not on this machine yet (looked at again),
# anything else = error (the board tries again, 3 times). Nothing in the lab folder is changed: the code comes from this
# campaign folder (read only in the container), states and results go to ~/Documents/hm64/runs/farm39/<file>/.
# Env: HM64_FARM_WORKERS, HM64_FARM_LIMIT (test: only the first N arrivals), HM64_FARM_NO_UPLOAD=1, HM64_RUN_ROOT.
# bash 3.2 / BSD tools.
set -euo pipefail
say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATH="$PATH:/Applications/Docker.app/Contents/Resources/bin:/usr/local/bin:/opt/homebrew/bin"; export PATH
jv() { python3 -I -c 'import json,sys
d = json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."): d = d[k]
print(d)' "$HERE/campaign.json" "$1"; }
CNAME=$(jv name); CVER=$(jv version); TAG=$(jv farm.tag); SSHA=$(jv farm.sha256); SFILE=$(jv farm.file); MODE=$(jv farm.mode); CHAINS=$(jv farm.chains); LIST=$(jv farm.list); ROM_SHA=$(jv rom_sha256)
[ -n "$TAG" ] && [ -n "$SSHA" ] && [ -n "$LIST" ] || die "campaign.json has no farm entry"
MACHINE=${HM64_MACHINE:-$(scutil --get LocalHostName 2>/dev/null || hostname -s 2>/dev/null || echo mac)}
MACHINE=$(printf '%s' "$MACHINE" | tr 'A-Z' 'a-z' | tr -c 'a-z0-9-' '-' | sed 's/--*/-/g; s/^-//; s/-$//')
IMAGE=${HM64_LAB_IMAGE:-hm64-lab:arm64}; PLATFORM=${HM64_LAB_PLATFORM:-linux/arm64}
HM64_DIR="$HOME/Documents/hm64"; RUN_ROOT=${HM64_RUN_ROOT:-$HM64_DIR/runs}; WORK="$RUN_ROOT/dogspots"; LAB="$WORK/hm64-lab"; D="$RUN_ROOT/farm39/$TAG"
LIMIT=${HM64_FARM_LIMIT:-0}
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
for f in lab/tools/coord.py lab/tools/jb_bag.py lab/tools/zigzag_campaign.py lab/hm64/zigzag.py lab/hm64/data/sprite_equivalence.json farm/farm2_campaign.py farm/farm2_jobs.py farm/farm_jobs.py farm/farmstate.py farm/vis_jobs.py tools/hm64_coord_sync.sh tools/hm64_after.sh tools/hm64_labdata.sh; do [ -f "$HERE/$f" ] || die "$f is not in this campaign ($HERE)"; done
[ ! -d "$HERE/lab/native" ] || die "this campaign must not carry the emulator's plugins (the image has its own)"

CAF=""; SYNC=""; HB=""; ALIVE=""; LOCKED=0; LOCK="$WORK/.running"
if command -v caffeinate >/dev/null 2>&1; then caffeinate -ims -w $$ & CAF=$!; fi
bye() { [ "$LOCKED" = 0 ] || { rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || true; }; for p in "$HB" "$ALIVE" "$SYNC" "$CAF"; do [ -z "$p" ] || kill "$p" 2>/dev/null || true; done; }
trap bye EXIT
command -v docker >/dev/null || die "docker not found"
docker info </dev/null >/dev/null 2>&1 || die "Docker is not running on this machine"
docker image inspect "$IMAGE" </dev/null >/dev/null 2>&1 || die "the image $IMAGE is not on this machine (start this through hm64_pool.sh)"
ROM="$LAB/data/rom/Harvest_Moon_64_USA.z64"
[ -f "$ROM" ] && [ "$(sha "$ROM")" = "$ROM_SHA" ] || die "the ROM is not at $ROM"

mkdir -p "$WORK"
if mkdir "$LOCK" 2>/dev/null; then echo "$$" > "$LOCK/pid"; LOCKED=1; else die "another lab run is going ($LOCK)"; fi
STAMP=$(date +%Y%m%d-%H%M%S); LOG="$WORK/run-farm-$TAG-$STAMP.log"; T_ALL=$(date +%s)
exec > >(tee -a "$LOG") 2>&1
say "FARM POWER NUT, game file $TAG ($CNAME $CVER, $MODE) on $MACHINE   $(date '+%a %H:%M')"

FREE_GB=$(df -Pk "$WORK" | awk 'NR==2 {print int($4 / 1048576)}')
[ "${FREE_GB:-0}" -ge "${HM64_FARM_MIN_GB:-6}" ] || die "less than ${HM64_FARM_MIN_GB:-6} GB free on the disk of $WORK"
SAVE=""
for d in "$HM64_DIR/sourcefiles/farmnut" "$HM64_DIR/sourcefiles" "$HOME/Downloads"; do
  [ -d "$d" ] || continue
  while IFS= read -r f; do
    if [ "$(sha "$f")" = "$SSHA" ]; then SAVE=$f; break; fi
  done < <(find -L "$d" -maxdepth 3 -type f -iname '*farmnut*.SaveRAM' ! -name '._*' 2>/dev/null | sort)
  [ -z "$SAVE" ] || break
done
if [ -z "$SAVE" ]; then
  echo "  the game file $SFILE (sha256 ${SSHA:0:12}...) is not on this machine yet: it comes from the LAN hub (~/Documents/hm64/sourcefiles/farmnut there)"
  exit 6
fi
echo "  game file: $SAVE"

COORD="$LAB/results/fullday/coord"; mkdir -p "$COORD"; rm -f "$COORD/.stop" "$COORD/.sync_ok"      # the folder the job board reads
HM64_COORD_ONCE=1 bash "$HERE/tools/hm64_coord_sync.sh" "$COORD" "$MACHINE" </dev/null || die "cannot reach the lab-coord branch on GitHub (network, or this machine's key). Nothing was run."
bash "$HERE/tools/hm64_coord_sync.sh" "$COORD" "$MACHINE" $$ </dev/null & SYNC=$!
( while :; do mkdir -p "$COORD/_pool" && printf 'hb %s\n' "$(date +%s)" > "$COORD/_pool/$MACHINE.claims.tmp" && mv "$COORD/_pool/$MACHINE.claims.tmp" "$COORD/_pool/$MACHINE.claims"; sleep 300; done ) </dev/null >/dev/null 2>&1 & ALIVE=$!
bag() { python3 -I "$HERE/lab/tools/jb_bag.py" "$1" "$COORD" "$LIST" "$MACHINE" </dev/null; }
last_sync() { touch "$COORD/.stop"; wait "$SYNC" 2>/dev/null || true; SYNC=""; rm -f "$COORD/.stop"; }
ST=$(bag claim)
if [ "$ST" = done ]; then echo "  done already"; last_sync; exit 0; fi
if [ "$ST" = held ]; then echo "  another machine has it"; last_sync; exit 5; fi
[ "$ST" = run ] || die "the claim answered '$ST'"
echo "  this machine takes it"
( while :; do bag hb >/dev/null 2>&1 || true; sleep 180; done ) </dev/null >/dev/null 2>&1 & HB=$!

mkdir -p "$D/out" "$D/store"; cp "$SAVE" "$D/save.SaveRAM"; chmod -R a+rwX "$D" 2>/dev/null || true
# 2026-12-22b: what version 2026-12-22a recorded is right and stays (its fault left lines out, it never wrote a wrong one): only what is missing is run
if [ -f "$D/version" ] && [ "$(cat "$D/version")" != "$CVER $SSHA" ] && [ "$(cat "$D/version")" != "2026-12-22a $SSHA" ]; then mv "$D/out" "$D/out.before-$STAMP"; mkdir -p "$D/out"; fi
echo "$CVER $SSHA" > "$D/version"
AS_USER=(); if [ "$(uname -s)" = Linux ]; then AS_USER=(--user "$(id -u):$(id -g)" -e HOME=/tmp); fi
box() { docker run --rm --platform "$PLATFORM" --shm-size 4g ${AS_USER[@]+"${AS_USER[@]}"} -v "$HERE:/kit:ro" -v "$D:/farm" -v "$(dirname "$ROM"):/rom:ro" -w /tmp \
    -e LAB=/kit/lab -e PYTHONPATH=/kit/lab -e HM64_ROM=/rom/Harvest_Moon_64_USA.z64 -e HM64_SRAM=/farm/save.SaveRAM -e HM64_ZZ_STORE=/farm/store -e M64H_CPU=dynarec -e PYTHONDONTWRITEBYTECODE=1 "$IMAGE" "$@" </dev/null; }
NCPU=$(box nproc 2>/dev/null || echo 2); WORKERS=${HM64_FARM_WORKERS:-}
if [ -z "$WORKERS" ]; then
  WORKERS=$(( NCPU > 2 ? NCPU - 1 : 1 )); IMG=$(docker image inspect "$IMAGE" --format '{{.Id}}' </dev/null 2>/dev/null | cut -c8-19); BF="$HM64_DIR/pool/bench_${IMG:-image}_${NCPU}.json"
  if [ -f "$BF" ]; then BW=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["best"])' "$BF" 2>/dev/null || true); if [ -n "$BW" ] && [ -z "$(printf '%s' "$BW" | tr -d '0-9')" ]; then WORKERS=$BW; fi; fi
fi
echo "  $WORKERS workers of $NCPU, container $IMAGE"
RC=0
box python3 /kit/farm/farm2_campaign.py /farm/out --mode "$MODE" --chains "$CHAINS" --workers "$WORKERS" --limit "$LIMIT" || RC=$?
kill "$HB" 2>/dev/null || true; HB=""
if [ "$RC" != 0 ]; then bag drop; last_sync; die "the run of $TAG ended with $RC (jobs missing; what is done stays in $D/out and is not run again)"; fi

say "the results of $TAG -> one zip, uploaded to lab-data in the background"
SEND="$RUN_ROOT/hm64-farm-$TAG-$STAMP"; mkdir -p "$SEND"; Z="$SEND/hm64-farm-$TAG@$MACHINE.zip"
( cd "$D/out" && find . -type f \( -name 'farm2_*.json' -o -name 'F*.jsonl' -o -name 'Z0_record.json' -o -name 'Z1_menus.jsonl' -o -name 'Z2_house.jsonl' \) | sort | zip -q -9 "$Z" -@ ) || die "zip failed"
if unzip -l "$Z" </dev/null | grep -Eiq '\.(z64|n64|v64|SaveRAM|sra|srm|sav|st|state)$'; then rm -f "$Z"; die "the zip would hold a game file"; fi
echo "  $Z ($(du -k "$Z" | cut -f1) KB)"
bag done; last_sync
rm -rf "$D/store" "$D/out/claims" "$D/save.SaveRAM"
cp "$LOG" "$SEND/run-farm-$TAG-$STAMP.log" 2>/dev/null || true
rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || true; LOCKED=0
if [ "${HM64_FARM_NO_UPLOAD:-0}" != 1 ]; then
  BG="$HM64_DIR/pool/bg/$CNAME-$STAMP"; mkdir -p "$BG/camp"
  ( cd "$HERE" && tar cf - tools campaign.json labdata_map.txt ) | ( cd "$BG/camp" && tar xf - ) || die "could not copy the upload tools to $BG/camp"
  nohup bash "$BG/camp/tools/hm64_after.sh" "$BG" "$LAB" "$HM64_DIR" any "$TAG" > "$BG/after.log" 2>&1 < /dev/null &
  echo "  upload going on in the background (log $BG/after.log)"
fi
echo; echo "FARM TABLE $TAG DONE on $MACHINE in $(( ($(date +%s) - T_ALL) / 60 )) min"
exit 0
