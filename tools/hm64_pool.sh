#!/bin/bash
# HM64 lab pool (2026-11-25): the container and the campaigns live on GitHub; every Mac runs the same thing.
#
#   bash hm64_pool.sh image-push                      (main Mac) put the container hm64-lab:arm64 on branch lab-image
#   bash hm64_pool.sh base-push                       (main Mac) put the lab code (no ROM / saves / results) on lab-campaigns
#   bash hm64_pool.sh campaign-push <folder>          (main Mac) put a campaign folder (campaign.json + its files) on lab-campaigns
#   bash hm64_pool.sh list                            the campaigns on GitHub
#   bash hm64_pool.sh run <campaign> [workers]          (campaigns made before 2026-12-06: topdown|bottomup|middleout)
#   bash hm64_pool.sh sync user@other-mac [campaign]  LAN: compare and copy sourcefiles/ and what a campaign needs from the main Mac
#   bash hm64_pool.sh pull user@main-mac [campaign]   LAN, started on the HELPER (for a machine the main Mac cannot ssh into,
#                                                     e.g. Ubuntu under Windows): fetch missing sourcefiles and the campaign's needs
#   bash hm64_pool.sh image-build                     (Linux x86-64 only) build the x86 container from the lab code on GitHub
#   bash hm64_pool.sh tools-push                      (main Mac) put THIS script on lab-campaigns/tools (no lab code is touched)
#
# 2026-11-26b: Linux x86-64 machines. There the container is hm64-lab:amd64 = the x86 mupen64plus 2.6.0 bundle image of
# the first lab (top-level Dockerfile of the lab code; compared with the ARM image on 2026-11-16: 0 differing rows),
# built on the machine itself; the runners get HM64_LAB_IMAGE / HM64_LAB_PLATFORM. Macs: nothing changes.
#
# 2026-11-26c: on Linux x86-64 the default container is hm64-lab:amd64-nd = mupen64plus 2.6.0 built from the pinned
# source with the "new dynarec" (the Macs' translator, for x86-64): on Thomas's PC 311.6 jobs/min against 123.1 of the
# bundle image, and the sunny no-horse gate as recorded (642 control casts, the same fast-check counts). It is built
# on the machine when missing. HM64_LAB_IMAGE=hm64-lab:amd64 still gives the bundle image. New: tools-push, and "run"
# hands over to a newer copy of this script when GitHub (lab-campaigns/tools) has one.
#
# 2026-11-26d: "sync" and "pull" wake the other machine first (wake-on-LAN) when tools/hm64_wake.sh knows it
# (bash tools/hm64_wake.sh add NAME user@host IP); a machine it does not know is contacted as before.
#
# 2026-11-27a: several campaigns, the whole pool.
#   bash hm64_pool.sh work topdown|bottomup|middleout [campaign ...]
#       works through the named campaigns (none named: the queue, tools/queue.txt on lab-campaigns) one after the other
#       on this machine. Before each, a helper that knows the main Mac (set-main) fetches what the campaign needs from
#       it. A campaign whose runner says "SKIPPED on this helper" (its dog-watch is not finished on the main Mac yet)
#       is tried again every 20 min (HM64_POOL_WORK_WAIT_MIN) for up to 36 h (HM64_POOL_WORK_HOURS); a campaign that
#       stops with an error is tried 3 times. The machine is kept awake for the whole time (Mac: caffeinate; Windows
#       under WSL: a PowerShell stay-awake request). Log of each campaign: ~/Documents/hm64/pool/work-<campaign>.log
#   bash hm64_pool.sh set-main user@main-mac      (a helper) where "work" fetches from; needs a key login to that Mac
#   bash hm64_pool.sh tools-push [campaign ...]   (main Mac) this script -> GitHub; with names: they become the queue
#   campaign.json "needs_when": {"<need>": "<file in the lab folder>"}: sync / pull leave a need alone until that file
#       exists on the main Mac (a dog-watch folder is only copied once its run has finished).
#
# 2026-11-27b: the whole pipeline of a new game file, unattended.
#   bash hm64_pool.sh newfile NAME [--sunny SAVE] [--rainy SAVE]      (main Mac) checks the save(s), makes the campaign
#       casts-NAME (dog-watch + casts) from kit/casts-template, pushes it and adds it to the queue. When the main Mac
#       has finished its casts it merges every machine's rows, builds the pier-zone plan and queues zones-NAME itself.
#   bash hm64_pool.sh queue-add NAME ... | queue-remove NAME ... | queue      (main Mac) the queue on GitHub
#   "work" with no campaign named now runs as a standing loop: it reads the queue again on every pass, leaves out what
#       this machine has finished (pool/work-done/), and when nothing is left it looks again every 20 min for up to
#       HM64_POOL_WORK_HOURS (240). Stop it with Ctrl-C or  touch ~/Documents/hm64/pool/work.stop
#   tools-push also puts the kit (the folder kit/ next to this script) on GitHub.
#
# 2026-11-27c: the pulse. Every machine writes what it is doing to the branch lab-pulse every 10 min:
#   <machine>.txt (its own section) and pulsecheck.txt (the queue + every machine's section), readable at
#   https://github.com/Nillows/HM64-RNG-Manipulations/blob/lab-pulse/pulsecheck.txt
#   bash hm64_pool.sh pulse        one report now        bash hm64_pool.sh pulse-loop   every HM64_PULSE_MIN (10) min
#   "work" starts the loop itself when none is running. The report is read from what is on the machine (lock folder,
#   newest logs, work loop, queue, finished list); it changes nothing in a run.
#
# 2026-11-28a: dog-watch first. On the main Mac each work pass first runs, in queue order, the dog-watch of every queued
#   campaign whose runner knows HM64_FILE_DOGWATCH_ONLY (the casts runners from kit 2026-11-28a on): phases 1 + 3 of each
#   save, nothing else (log pool/work-<campaign>.dw.log, marker pool/dw-done/<campaign>@<version>). Only then the normal
#   pass. So the helpers find the cast blocks of every queued campaign as soon as its dog-watch is done, instead of
#   waiting for this Mac to finish the casts of the campaign before. HM64_POOL_DW_FIRST=0 turns it off. Helpers: no change.
#
# 2026-12-01a: maintenance after the first full round of the rolling worker (Claude's audit of the lab-coord claims):
#   - the work loop hands over to a newer pool script on GitHub between passes (no restart of the machines needed for
#     script changes any more; HM64_POOL_NO_SELFUPDATE=1 turns it off) and restarts its pulse with it
#   - waiting and idle machines look again every 5 min (was 20; HM64_POOL_WORK_WAIT_MIN); a helper runs a campaign only
#     when the main Mac has finished at least one of the things it needs (campaign.json needs_when) - no runner start-up
#     (lab checks, reference routes) every pass just to hear that it must wait
#   - dog-watch first now in two steps on the main Mac: phase 1 of every queued file first (5-10 min each; the helpers
#     cast from it), then phase 3 of each (runners that know HM64_FILE_DOGWATCH_ONLY=p1, kit 2026-12-01)
#   - the runners' upload to lab-data and the Nut-check plan run in the background (pool/bg/<campaign>-<time>/); the work
#     loop starts such a job again when a reboot or a closed session cut it (3 tries), and drops finished ones after 14 days
#   - the pulse finds the work loop with ps (pgrep left out the work loop on the main Mac: a false "NOT running") and
#     shows the background jobs and the work loop's own script version
#
# 2026-12-06a: THE JOB BOARD (Thomas: "remove the 'special-ness' of my m4 ... each job type is split and shared";
#   "they just grab whatever bag of concrete, or wood is available on the skid"; "their job priorities will be pinned
#   such that they can work together, but individually on the total workload").
#   bash hm64_pool.sh work                      the same on every machine: no direction, no main Mac (an old direction
#                                               word is ignored; loops that hand over to this script keep running)
#   Campaigns with "jobs" + "board" in campaign.json (casts kit 2026-12-06a, the zones campaigns their Nut plan makes)
#   are worked as bags on one board, in this priority: dogwatch (phase 1 of each save = one bag, phase 3 = shared
#   lists, the assembly = one bag), casts (the cast lists), nutplan (one bag per file, once its casts are done), zones
#   (the Nut-check lists); within a job type in queue order. A machine always takes the first runnable bag: not done,
#   its foundation done, a free part (or a list nobody opened yet). When every part left of a list is held by another
#   machine the runner goes on (skid empty) instead of waiting; between lists it hands back to the board when work of a
#   higher priority is free. Nothing runnable anywhere: the loop looks again every 2 min.
#   Claims stay on lab-coord (each machine writes only its own file; the earlier claim keeps a part, tie: smaller name).
#   The LAN hub = the machine the others reach over ssh (pool/main.txt on the others, "set-main"; it has none itself):
#   phase-1 files, beach savestates and assembled dog-watch folders go there (hub-push) and come from there (hub-pull);
#   never to GitHub. Each machine uploads its own rows to lab-data as before (no waiting for any other machine).
#   bash hm64_pool.sh board                     the board as this machine sees it (also in the pulse)
#   hub-has / hub-pull / hub-push / board-higher: used by the runners.
#   Campaigns without "jobs" (made before 2026-12-06) run as before (the LAN hub = topdown, the others bottomup).
#   queue-add / queue-remove work on every machine (the Nut plan can be made on any of them).
# 2026-12-06b A MACHINE THAT LEAVES THE POOL (Thomas: "add some logic to detect when this happens so the other two, or 1,
#   contextually knows that work has to get done"): every machine writes a sign of life to lab-coord every few minutes
#   (coord/_pool/<machine>.claims; the loop on each pass, the runner every 5 min while it runs), so an idle machine is
#   not taken for a lost one. At the end of the dog-watch (its assembly) and of the casts (the Nut-plan bag) the machine
#   doing it checks the rows on GitHub: a part marked done whose rows are not there, by a machine silent on lab-coord
#   for HM64_JB_LOST_MIN (60) minutes, is reopened (coord.py "redo") and the board puts it first again for everyone
#   left. Parts that machine had only claimed were already free after 30 min. A job that ended with an error or a cut
#   runs again first on the machine itself (pool/jb/unsent), so a machine that comes back uploads its rows.
# 2026-12-06c the board reads a campaign's dog-watch lists from campaign.json board.dw_lists when it has them (snow wave 1:
#   Z8p0 Z8p1 only - the Z7 casts are left out, Thomas 17:50).
# 2026-12-07a a job that ends with 6 (waiting on another machine: a foundation, or its upload) is left alone for
#   HM64_JB_WAIT_MIN (20) min, not 5: from 03:00 your M4 tried the two waiting dog-watch assemblies in turn for 5 h and
#   never cast. The pulse shows why an after-run upload FAILED (its STOP / push lines).
#
# ROM, saves in sourcefiles/ and savestates travel only over the LAN (sync) or by hand; never to GitHub.
POOL_REV="2026-12-07a"
set -u
CMD=${1:-}
[ $# -gt 0 ] && shift
HM64_DIR="$HOME/Documents/hm64"
LAB=${HM64_LAB:-$HM64_DIR/runs/dogspots/hm64-lab}
POOL="$HM64_DIR/pool"
REMOTE=${HM64_POOL_REMOTE:-git@github.com:Nillows/HM64-RNG-Manipulations.git}
RAW=${HM64_POOL_RAW:-https://raw.githubusercontent.com/Nillows/HM64-RNG-Manipulations/main}
TAG=hm64-lab:arm64
PLAT=linux/arm64
X86=no
if [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ]; then X86=yes; TAG=${HM64_LAB_IMAGE:-hm64-lab:amd64-nd}; PLAT=linux/amd64; fi
HM64_LAB_IMAGE=$TAG; HM64_LAB_PLATFORM=$PLAT; export HM64_LAB_IMAGE HM64_LAB_PLATFORM
KEY="$HOME/.ssh/hm64_github_ed25519"
PATH="$PATH:/Applications/Docker.app/Contents/Resources/bin:/usr/local/bin:/opt/homebrew/bin"; export PATH
COPYFILE_DISABLE=1; export COPYFILE_DISABLE
if [ -f "$KEY" ]; then GIT_SSH_COMMAND="ssh -i '$KEY' -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=20"; export GIT_SSH_COMMAND; fi
say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }
wake_first() { if [ -f "$HM64_DIR/tools/hm64_wake.sh" ]; then bash "$HM64_DIR/tools/hm64_wake.sh" wake-target "$1" </dev/null || true; fi; }
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
gitc() { git -c user.name="hm64-lab" -c user.email="hm64-lab@users.noreply.github.com" "$@"; }
forbidden() { grep -i -E '\.(z64|n64|v64|saveram|sra|srm|sav|st|state)$' || true; }
docker_up() {
  command -v docker >/dev/null 2>&1 || die "docker not found (is Docker Desktop installed?)"
  if docker info >/dev/null 2>&1; then return 0; fi
  open -a Docker >/dev/null 2>&1 || true
  local n=0
  until docker info >/dev/null 2>&1; do n=$((n + 1)); [ "$n" -lt 36 ] || die "Docker is not running and did not start in 3 minutes"; sleep 5; done
}
# fetch_branch BRANCH DIR: DIR becomes the newest commit of BRANCH (shallow); returns 1 if the branch does not exist
fetch_branch() {
  local b=$1 d=$2
  mkdir -p "$d"
  [ -d "$d/.git" ] || { git -C "$d" init -q && git -C "$d" remote add origin "$REMOTE"; }
  git -C "$d" remote set-url origin "$REMOTE"
  git -C "$d" fetch -q --depth 1 origin "$b" </dev/null 2>/dev/null || return 1
  git -C "$d" checkout -q -f --detach FETCH_HEAD && git -C "$d" clean -q -fdx
}
# push_one BRANCH DIR MESSAGE: DIR's files become ONE new commit that replaces the branch (no history kept)
push_orphan() {
  local b=$1 d=$2 m=$3
  rm -rf "$d/.git"; git -C "$d" init -q; git -C "$d" checkout -q --orphan "$b"
  git -C "$d" remote add origin "$REMOTE"; git -C "$d" add -A .
  gitc -C "$d" commit -q -m "$m" || die "nothing to commit in $d"
  git -C "$d" push -q -f origin "HEAD:$b" </dev/null || die "push to branch $b failed (network or this Mac's GitHub key)"
}
jget() { python3 -I -c 'import json,sys
d=json.load(open(sys.argv[1]))
for k in sys.argv[2].split("."):
    d=d[int(k)] if isinstance(d,list) else d.get(k,"")
    if d=="" : break
print(d if not isinstance(d,(dict,list)) else json.dumps(d))' "$1" "$2"; }

image_push() {
  docker_up
  local id w n
  id=$(docker image inspect "$TAG" --format '{{.Id}}' 2>/dev/null) || die "the image $TAG is not on this Mac"
  say "container $TAG ($id) -> branch lab-image"
  w="$POOL/image-out"; rm -rf "$w"; mkdir -p "$w"
  if fetch_branch lab-image "$POOL/image-in" && [ -f "$POOL/image-in/image.json" ] && [ "$(jget "$POOL/image-in/image.json" id)" = "$id" ]; then echo "  GitHub already has this container: nothing to do"; return 0; fi
  if docker run --rm "$TAG" sh -c 'find / -xdev -type f 2>/dev/null' | grep -v '^/var/lib/shells.state$' | forbidden | grep -q .; then die "the container holds a ROM / save / savestate file: it must not go to GitHub. Tell Claude."; fi
  echo "  saving and compressing (a minute or two) ..."
  docker save "$TAG" | gzip -6 > "$w/image.tar.gz" || die "docker save failed"
  ( cd "$w" && split -b 90m image.tar.gz image.tar.gz.part- && rm image.tar.gz ) || die "split failed"
  { printf '{"tag": "%s", "id": "%s", "made": "%s", "parts": [' "$TAG" "$id" "$(date '+%Y-%m-%d %H:%M')"; n=0
    for f in "$w"/image.tar.gz.part-*; do [ "$n" = 0 ] || printf ', '; printf '{"name": "%s", "sha256": "%s"}' "$(basename "$f")" "$(sha "$f")"; n=$((n + 1)); done
    printf ']}\n'; } > "$w/image.json"
  printf '%s\n' "The HM64 lab container ($TAG), compressed and split. Loaded by tools: bash hm64_pool.sh run ... (or: cat image.tar.gz.part-* | gunzip | docker load)." > "$w/README.md"
  push_orphan lab-image "$w" "container $id"
  echo "  pushed: $(ls "$w" | grep -c part-) parts, $(du -sh "$w" | cut -f1)"; rm -rf "$w"
}
image_build_x86() {   # the x86 container, built here from the lab code on GitHub (no ROM, no saves in it)
  docker_up
  local t="$POOL/campaigns/base/hm64-lab-code.tar.gz" w="$POOL/x86-build" bs
  [ -f "$t" ] || die "no lab code on GitHub (lab-campaigns/base)"
  check_manifest "$POOL/campaigns/base"
  bs=$(sha "$t")
  rm -rf "$w"; mkdir -p "$w"
  ( cd "$w" && tar xzf "$t" ./Dockerfile ./.dockerignore ./native ./vendor/mupen64plus-bundle-linux64-2.6.0.tar.gz 2>/dev/null; [ -f Dockerfile ] && [ -d native ] && [ -f vendor/mupen64plus-bundle-linux64-2.6.0.tar.gz ] ) || die "the lab code on GitHub has no x86 container recipe (Dockerfile, native/, vendor/ bundle)"
  rm -rf "$w/native/build"
  if ( cd "$w" && find . -type f ) | forbidden | grep -q .; then die "the container recipe holds a ROM / save / savestate file: not built. Tell Claude."; fi
  echo "  building $TAG from the lab code ${bs:0:12}... (first time: 5 to 15 minutes, needs the internet for Ubuntu packages)"
  docker build --platform "$PLAT" --build-arg INSTALL_CLAUDE=0 --build-arg USER_UID="$(id -u)" --build-arg USER_GID="$(id -g)" --label "hm64.base=$bs" -t "$TAG" "$w" > "$POOL/x86-build.log" 2>&1 </dev/null || { tail -n 25 "$POOL/x86-build.log"; die "the container build failed (whole log: $POOL/x86-build.log)"; }
  docker run --rm --platform "$PLAT" "$TAG" python3 -c "import ctypes, platform; [ctypes.CDLL('/opt/m64h/native/build/' + n) for n in ('mupen64plus-video-hook.so', 'mupen64plus-input-script.so')]; ctypes.CDLL('/opt/mupen64plus/libmupen64plus.so.2'); print('  emulator core and plugins load on', platform.machine())" </dev/null || die "the emulator does not load in the built container"
  rm -rf "$w"
  echo "  container: built $(docker image inspect "$TAG" --format '{{.Id}}')"
}
image_build_x86_nd() {   # the fast x86 container: the ARM recipe of the lab code, for x86-64, with the new dynarec
  docker_up
  local t="$POOL/campaigns/base/hm64-lab-code.tar.gz" w="$POOL/x86-nd-build" bs
  [ -f "$t" ] || die "no lab code on GitHub (lab-campaigns/base)"
  check_manifest "$POOL/campaigns/base"
  bs=$(sha "$t")
  rm -rf "$w"; mkdir -p "$w"
  ( cd "$w" && tar xzf "$t" ./docker/Dockerfile.arm64 ./.dockerignore ./native ./vendor/mupen64plus-core-2.6.0-b0d68c20.tar.gz ./vendor/mupen64plus-rsp-hle-2.6.0-2798e65d.tar.gz 2>/dev/null; [ -f docker/Dockerfile.arm64 ] && [ -d native ] && [ -f vendor/mupen64plus-core-2.6.0-b0d68c20.tar.gz ] && [ -f vendor/mupen64plus-rsp-hle-2.6.0-2798e65d.tar.gz ] ) || die "the lab code on GitHub lacks the emulator sources (docker/Dockerfile.arm64, native/, vendor/)"
  rm -rf "$w/native/build"
  sed -e 's#^FROM --platform=linux/arm64 ubuntu:24.04#FROM --platform=linux/amd64 ubuntu:24.04#' -e 's#libsdl2-dev libpng-dev zlib1g-dev libgl-dev \\#libsdl2-dev libpng-dev zlib1g-dev libgl-dev nasm \\#' -e 's#all OSD=0 VULKAN=0 OPTFLAGS=#all OSD=0 VULKAN=0 NEW_DYNAREC=1 OPTFLAGS=#' "$w/docker/Dockerfile.arm64" > "$w/Dockerfile.nd"
  grep -q 'platform=linux/amd64' "$w/Dockerfile.nd" && grep -q 'NEW_DYNAREC=1' "$w/Dockerfile.nd" && grep -q 'libgl-dev nasm' "$w/Dockerfile.nd" || die "the container recipe could not be adapted (the lab code's ARM recipe changed). Tell Claude."
  if ( cd "$w" && find . -type f ) | forbidden | grep -q .; then die "the container recipe holds a ROM / save / savestate file: not built. Tell Claude."; fi
  echo "  building $TAG from the lab code ${bs:0:12}... (the emulator from source; 3 to 10 minutes, needs the internet for Ubuntu packages)"
  docker build --platform "$PLAT" --label "hm64.base=$bs" -t "$TAG" -f "$w/Dockerfile.nd" "$w" > "$POOL/x86-nd-build.log" 2>&1 </dev/null || { tail -n 25 "$POOL/x86-nd-build.log"; die "the container build failed (whole log: $POOL/x86-nd-build.log)"; }
  docker run --rm --platform "$PLAT" "$TAG" python3 -c "import ctypes, platform; [ctypes.CDLL('/opt/m64h/native/build/' + n) for n in ('mupen64plus-video-hook.so', 'mupen64plus-input-script.so')]; ctypes.CDLL('/opt/mupen64plus/libmupen64plus.so.2'); print('  emulator core and plugins load on', platform.machine())" </dev/null || die "the emulator does not load in the built container"
  rm -rf "$w"
  echo "  container: built $(docker image inspect "$TAG" --format '{{.Id}}')"
}
image_ensure() {   # image_ensure [wanted id]
  docker_up
  local want=${1:-} have d f p s
  if [ "$X86" = yes ]; then
    have=$(docker image inspect "$TAG" --format '{{.Id}}' 2>/dev/null || true)
    if [ -n "$have" ]; then echo "  container: x86 image $TAG ($have), built on this machine (the campaign's ARM container $want is for the Macs)"; return 0; fi
    if [ "$TAG" = hm64-lab:amd64 ]; then image_build_x86; else image_build_x86_nd; fi
    return 0
  fi
  have=$(docker image inspect "$TAG" --format '{{.Id}}' 2>/dev/null || true)
  d="$POOL/image-in"
  if [ -n "$want" ] && [ "$have" = "$want" ]; then echo "  container: up to date ($have)"; return 0; fi
  fetch_branch lab-image "$d" || die "no container on GitHub yet (branch lab-image): on the main Mac run  bash hm64_pool.sh image-push"
  [ -z "$want" ] && want=$(jget "$d/image.json" id)
  [ "$(jget "$d/image.json" id)" = "$want" ] || die "GitHub's container ($(jget "$d/image.json" id)) is not the one this campaign names ($want): on the main Mac run  bash hm64_pool.sh image-push"
  if [ "$have" = "$want" ]; then echo "  container: up to date ($have)"; return 0; fi
  echo "  container: this Mac has ${have:-none}, the campaign wants $want -> loading it from GitHub's copy"
  python3 -I -c 'import json,sys
for p in json.load(open(sys.argv[1]))["parts"]: print(p["name"], p["sha256"])' "$d/image.json" > "$d/.parts" || die "image.json unreadable"
  while read -r p s; do [ "$(sha "$d/$p")" = "$s" ] || die "container part $p is damaged (sha256)"; done < "$d/.parts"
  ( cd "$d" && cat $(cut -d' ' -f1 .parts) ) | gunzip | docker load >/dev/null || die "docker load failed"
  have=$(docker image inspect "$TAG" --format '{{.Id}}' 2>/dev/null || true)
  [ "$have" = "$want" ] || die "the loaded container is $have, not $want"
  echo "  container: loaded ($have)"
}
GLOCK="$POOL/.campaigns.lock"; GHELD=0
glock() {        # one process at a time in the clone $POOL/campaigns (a work loop and a push can meet)
  local i=0
  [ "$GHELD" = 0 ] || return 0
  mkdir -p "$POOL"
  until mkdir "$GLOCK" 2>/dev/null; do
    i=$((i + 1))
    if [ "$i" -gt 150 ]; then echo "  (the lock $GLOCK is older than 5 min: taken over)"; rmdir "$GLOCK" 2>/dev/null || true; fi
    sleep 2
  done
  GHELD=1
}
gunlock() { if [ "$GHELD" = 1 ]; then rmdir "$GLOCK" 2>/dev/null || true; GHELD=0; fi; }
CAF=""; WIN=""
on_exit() { gunlock; [ -z "$CAF" ] || kill "$CAF" 2>/dev/null; [ -z "$WIN" ] || kill "$WIN" 2>/dev/null; }
trap on_exit EXIT
camp_clone() {   # the lab-campaigns branch with history, pushable -> $POOL/campaigns
  local held=$GHELD rc
  glock; camp_clone_locked; rc=$?
  [ "$held" = 1 ] || gunlock
  return $rc
}
camp_clone_locked() {
  local d="$POOL/campaigns"
  if [ -d "$d/.git" ]; then git -C "$d" fetch -q origin lab-campaigns </dev/null 2>/dev/null && git -C "$d" reset -q --hard origin/lab-campaigns && return 0; fi
  rm -rf "$d"; mkdir -p "$POOL"
  if git clone -q --single-branch --branch lab-campaigns "$REMOTE" "$d" </dev/null 2>/dev/null; then return 0; fi
  git ls-remote "$REMOTE" >/dev/null 2>&1 </dev/null || die "cannot reach GitHub (network or this Mac's GitHub key)"
  mkdir -p "$d"; git -C "$d" init -q; git -C "$d" checkout -q --orphan lab-campaigns; git -C "$d" remote add origin "$REMOTE"
  printf '%s\n' "HM64 lab campaigns: one folder per campaign (campaign.json + its files, MANIFEST.sha256), base/ = the lab code. No ROM, saves or savestates." > "$d/README.md"
  git -C "$d" add README.md; gitc -C "$d" commit -q -m "lab-campaigns: start"
  git -C "$d" push -q -u origin lab-campaigns </dev/null || die "push to lab-campaigns failed"
}
put_folder() {   # put_folder SRC NAME: SRC becomes campaigns/NAME with a manifest, committed and pushed
  local held=$GHELD rc
  glock; put_folder_locked "$@"; rc=$?
  [ "$held" = 1 ] || gunlock
  return $rc
}
put_folder_locked() {
  local src=$1 name=$2 d
  camp_clone; d="$POOL/campaigns/$name"
  if ( cd "$src" && find . -type f ) | forbidden | grep -q .; then die "$src holds a ROM / save / savestate file: not uploaded. $( (cd "$src" && find . -type f) | forbidden | head -n 3 | tr '\n' ' ')"; fi
  rm -rf "$d"; mkdir -p "$d"; ( cd "$src" && tar cf - --exclude .git --exclude __pycache__ --exclude .DS_Store . ) | ( cd "$d" && tar xf - )
  ( cd "$d" && find . -type f ! -name MANIFEST.sha256 | sort | while IFS= read -r f; do printf '%s  %s\n' "$(sha "$f")" "$f"; done > MANIFEST.sha256 )
  git -C "$POOL/campaigns" add -A "$name"
  if git -C "$POOL/campaigns" diff --cached --quiet; then echo "  GitHub already has exactly this: nothing to do"; return 0; fi
  gitc -C "$POOL/campaigns" commit -q -m "$name: $(date '+%Y-%m-%d %H:%M')"
  git -C "$POOL/campaigns" push -q origin lab-campaigns </dev/null || die "push to lab-campaigns failed"
  echo "  pushed $name ($(wc -l < "$d/MANIFEST.sha256" | tr -d ' ') files, $(du -sh "$d" | cut -f1))"
}
check_manifest() { ( cd "$1" && shasum -a 256 -c MANIFEST.sha256 >/dev/null 2>&1 ) || die "$1 does not match its MANIFEST.sha256 (damaged download?)"; }
base_push() {
  [ -d "$LAB" ] || die "no lab work folder here ($LAB)"
  say "lab code of $LAB -> lab-campaigns/base"
  local w="$POOL/base-out"; rm -rf "$w"; mkdir -p "$w"
  ( cd "$LAB" && tar czf "$w/hm64-lab-code.tar.gz" --exclude ./data --exclude ./results --exclude ./states --exclude '__pycache__' --exclude '.running' --exclude '*.z64' --exclude '*.SaveRAM' --exclude '*.st' --exclude '*.state' --exclude '*.sra' . ) || die "tar failed"
  if tar tzf "$w/hm64-lab-code.tar.gz" | forbidden | grep -q .; then die "the code bundle would hold a ROM / save / savestate: $(tar tzf "$w/hm64-lab-code.tar.gz" | forbidden | head -n 3 | tr '\n' ' ')"; fi
  [ "$(wc -c < "$w/hm64-lab-code.tar.gz")" -lt 94000000 ] || die "the code bundle is over 94 MB ($(du -sh "$w/hm64-lab-code.tar.gz" | cut -f1)): tell Claude what is in $LAB"
  put_folder "$w" base; rm -rf "$w"
  say "this script -> lab-campaigns/tools (so any Mac can fetch it)"
  mkdir -p "$w"; cp "$0" "$w/hm64_pool.sh"; put_folder "$w" tools; rm -rf "$w"
}
find_rom() {     # find_rom SHA: path of a file with that sha256 in sourcefiles/ or the lab
  local want=$1 f
  if [ -f "$LAB/data/rom/Harvest_Moon_64_USA.z64" ] && [ "$(sha "$LAB/data/rom/Harvest_Moon_64_USA.z64")" = "$want" ]; then printf '%s\n' "$LAB/data/rom/Harvest_Moon_64_USA.z64"; return 0; fi
  while IFS= read -r f; do if [ "$(sha "$f")" = "$want" ]; then printf '%s\n' "$f"; return 0; fi; done < <(find -L "$HM64_DIR/sourcefiles" -maxdepth 3 -type f \( -iname '*.z64' -o -iname '*.n64' \) 2>/dev/null)
  return 1
}
lock_stale() {   # 0 = runs/dogspots/.running was left by a lab run that is gone (2026-12-06b; the job board picks work up
  # again after a cut, so a lock left behind must not stop the machine). The runners from kit 2026-12-06b write their pid
  # into it; an older lock without one counts as left behind when no lab runner is running and it is 10+ min old.
  local L="$HM64_DIR/runs/dogspots/.running" p
  [ -d "$L" ] || return 1
  p=$(cut -d' ' -f1 "$L/pid" 2>/dev/null || true)
  if [ -n "$p" ]; then
    if ps -p "$p" -o command= 2>/dev/null | grep -q 'run_hm64'; then return 1; fi
    return 0
  fi
  if ps ax -o command= 2>/dev/null | grep -v grep | grep -q 'run_hm64_'; then return 1; fi
  [ -n "$(find "$L" -maxdepth 0 -mmin +10 2>/dev/null)" ]
}
run_campaign() {
  local name=${1:-} order=${2:-} workers=${3:-} c j f s p want rom n i
  case "$order" in [0-9]*) workers=$order; order="" ;; esac
  if [ -f "$POOL/campaigns/$name/campaign.json" ] && is_jb "$name"; then order=any     # 2026-12-06a: the job board, no direction
  else case "$order" in topdown|bottomup|middleout) ;; *) die "usage: bash hm64_pool.sh run <campaign> [topdown|bottomup|middleout (campaigns made before 2026-12-06)] [workers]" ;; esac; fi
  if lock_stale; then rm -rf "$HM64_DIR/runs/dogspots/.running"; echo "  (runs/dogspots/.running was left by a lab run that was cut - closed terminal, reboot, kill: removed)"; fi
  [ ! -d "$HM64_DIR/runs/dogspots/.running" ] || die "a lab run is going on this Mac ($HM64_DIR/runs/dogspots/.running): one at a time. If none is running, delete that folder."
  say "campaign $name ($order) on $(scutil --get LocalHostName 2>/dev/null || hostname -s)   pool script $POOL_REV"
  camp_clone; c="$POOL/campaigns/$name"; j="$c/campaign.json"
  f="$POOL/campaigns/tools/hm64_pool.sh"
  if [ -z "${HM64_POOL_HANDED:-}" ] && [ -f "$f" ]; then
    s=$(grep -m1 '^POOL_REV=' "$f" | cut -d'"' -f2 || true)
    if [ -n "$s" ] && [[ "$s" > "$POOL_REV" ]]; then
      echo "  GitHub has a newer pool script ($s): handing over to it"
      HM64_POOL_HANDED=1; export HM64_POOL_HANDED
      exec bash "$f" run "$name" ${order:+"$order"} $workers </dev/null
    fi
  fi
  [ -f "$j" ] || die "no campaign '$name' on GitHub. There are: $(cd "$POOL/campaigns" && ls -d */ 2>/dev/null | tr -d / | grep -v -E '^(base|tools)$' | tr '\n' ' ')"
  check_manifest "$c"
  echo "  $(jget "$j" title)   (version $(jget "$j" version))"
  say "1/4 the container"
  image_ensure "$(jget "$j" image.id)"
  say "2/4 the lab code"
  want=$(jget "$j" base_sha256)
  [ -f "$POOL/campaigns/base/hm64-lab-code.tar.gz" ] || die "no lab code on GitHub (lab-campaigns/base): on the main Mac run  bash hm64_pool.sh base-push"
  check_manifest "$POOL/campaigns/base"
  [ -z "$want" ] || [ "$(sha "$POOL/campaigns/base/hm64-lab-code.tar.gz")" = "$want" ] || die "GitHub's lab code is not the version this campaign names: on the main Mac run base-push and campaign-push again"
  mkdir -p "$LAB"
  if [ -f "$LAB/.pool_base" ] && [ "$(cat "$LAB/.pool_base")" = "$(sha "$POOL/campaigns/base/hm64-lab-code.tar.gz")" ]; then echo "  lab code: up to date"
  elif [ -f "$LAB/tools/zigzag_campaign.py" ] && [ ! -f "$LAB/.pool_base" ] && [ "${HM64_POOL_KEEP_LAB:-1}" = 1 ]; then echo "  lab code: this Mac has its own lab folder (not from GitHub): kept as it is"
  else ( cd "$LAB" && tar xzf "$POOL/campaigns/base/hm64-lab-code.tar.gz" 2>/dev/null; [ -f tools/zigzag_campaign.py ] ) || die "unpacking the lab code failed"; sha "$POOL/campaigns/base/hm64-lab-code.tar.gz" > "$LAB/.pool_base"; echo "  lab code: installed from GitHub"; fi
  say "3/4 ROM, saves, and what this campaign needs from the main Mac"
  want=$(jget "$j" rom_sha256)
  rom=$(find_rom "$want") || die "the ROM (sha256 ${want:0:12}...) is not on this Mac: put it into ~/Documents/hm64/sourcefiles/ and run this again"
  mkdir -p "$LAB/data/rom"; chmod -R u+w "$LAB/data" 2>/dev/null || true
  [ "$rom" = "$LAB/data/rom/Harvest_Moon_64_USA.z64" ] || cp "$rom" "$LAB/data/rom/Harvest_Moon_64_USA.z64"
  echo "  ROM: sha256 ok"
  n=$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1])).get("saves",[])))' "$j")
  i=0
  while [ "$i" -lt "$n" ]; do
    f=$(jget "$j" "saves.$i.file"); s=$(jget "$j" "saves.$i.sha256"); p=$(jget "$j" "saves.$i.repo_path")
    mkdir -p "$HM64_DIR/sourcefiles/pool"
    if [ -n "$(find -L "$HM64_DIR/sourcefiles" "$LAB/data/saves_dogspots" -maxdepth 3 -type f 2>/dev/null | while IFS= read -r x; do [ "$(sha "$x")" = "$s" ] && { echo y; break; }; done)" ]; then echo "  save $f: on this Mac"
    elif [ -n "$p" ] && curl -fsSL --max-time 60 "$RAW/$(printf '%s' "$p" | sed 's/ /%20/g')" -o "$HM64_DIR/sourcefiles/pool/$f" 2>/dev/null && [ "$(sha "$HM64_DIR/sourcefiles/pool/$f")" = "$s" ]; then echo "  save $f: fetched from the repo's $p"
    else rm -f "$HM64_DIR/sourcefiles/pool/$f"; die "the save $f (sha256 ${s:0:12}...) is not on this Mac and not at $p in the repo: copy it into ~/Documents/hm64/sourcefiles/ (or run  bash hm64_pool.sh sync  from the main Mac)"; fi
    i=$((i + 1))
  done
  n=$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1])).get("needs",[])))' "$j")
  i=0
  while [ "$i" -lt "$n" ]; do
    p=$(jget "$j" "needs.$i")
    [ -e "$LAB/$p" ] || echo "  note: $p is not on this Mac (comes from the main Mac:  bash hm64_pool.sh sync user@this-mac $name ). The runner says what it can do without it."
    i=$((i + 1))
  done
  say "4/4 the run"
  f=$(jget "$j" runner)
  [ -f "$c/$f" ] || die "the campaign has no runner $f"
  w="$POOL/run/$name"; rm -rf "$w"; mkdir -p "$w"; ( cd "$c" && tar cf - . ) | ( cd "$w" && tar xf - )
  cd "$w" || die "no $w"
  HM64_POOL_SCRIPT="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"; HM64_HUB=$(hub_host); export HM64_POOL_SCRIPT HM64_HUB
  exec bash "$f" "$order" $workers </dev/null
}
dw_first_pass() {   # dw_first_pass PASS ORDER CAMPAIGN...: the main Mac's dog-watch-only runs before its normal pass (2026-11-28a)
  # 2026-12-01a: first phase 1 of every queued file (runners that know HM64_FILE_DOGWATCH_ONLY=p1), then phase 3 of each
  local pass=$1 order=$2 c v r log rc mode mk; shift 2
  for mode in p1 1; do
    for c in "$@"; do
      [ ! -f "$POOL/work.stop" ] || break 2
      v=$(jget "$POOL/campaigns/$c/campaign.json" version)
      [ ! -f "$POOL/dw-done/$c@$v" ] || continue
      r=$(jget "$POOL/campaigns/$c/campaign.json" runner)
      [ -n "$r" ] && grep -q 'HM64_FILE_DOGWATCH_ONLY' "$POOL/campaigns/$c/$r" 2>/dev/null || continue
      mk="$c@$v"; log="$POOL/work-$c.dw.log"
      if [ "$mode" = p1 ]; then
        grep -q '0|1|p1' "$POOL/campaigns/$c/$r" 2>/dev/null || continue
        mk="$c@$v.p1"; log="$POOL/work-$c.p1.log"
        [ ! -f "$POOL/dw-done/$mk" ] || continue
        say "dog-watch-first pass $pass: campaign $c ($v) - phase 1 of its dog-watch, so the helpers can cast it"
      else
        say "dog-watch-first pass $pass: campaign $c ($v) - the rest of its dog-watch (phase 3)"
      fi
      HM64_FILE_DOGWATCH_ONLY=$mode ${HM64_POOL_RUN_CMD:-bash "$0" run} "$c" "$order" </dev/null 2>&1 | tee "$log"
      rc=${PIPESTATUS[0]}
      if [ "$rc" = 0 ]; then
        mkdir -p "$POOL/dw-done"; date '+%Y-%m-%d %H:%M' > "$POOL/dw-done/$mk"
        if [ "$mode" = p1 ]; then echo "  phase 1 of $c done on this Mac: the helpers can take its cast blocks"; else echo "  dog-watch of $c done on this Mac"; fi
      else
        echo "  the dog-watch-only run ($mode) of $c stopped (exit $rc; log $log): its normal pass runs it again"
        cp "$log" "$POOL/work-$c.dw.failed-$(date +%H%M%S).log" 2>/dev/null || true
      fi
    done
  done
  return 0
}
need_ready() {   # need_ready CAMPAIGN (a helper, after the pull): 0 = no needs_when, or at least one of them is here
  python3 -I -c 'import json, os, sys
w = json.load(open(sys.argv[1])).get("needs_when") or {}
sys.exit(0 if not w or any(os.path.exists(os.path.join(sys.argv[2], v)) for v in w.values()) else 1)' "$POOL/campaigns/$1/campaign.json" "$LAB" 2>/dev/null
}
bg_check() {     # the background after-run jobs (2026-12-01a): start again what a reboot or a closed session cut (3 tries); drop old ones
  local d st p n
  for d in "$POOL"/bg/*; do
    [ -f "$d/status" ] && [ -f "$d/camp/tools/hm64_after.sh" ] || continue
    st=$(head -n 1 "$d/status" 2>/dev/null)
    case "$st" in done*) [ -z "$(find "$d/status" -mtime +14 2>/dev/null)" ] || rm -rf "$d"; continue ;; esac
    p=$(cat "$d/pid" 2>/dev/null || true)
    if [ -n "$p" ] && ps -p "$p" -o command= 2>/dev/null | grep -q 'hm64_after.sh'; then continue; fi
    n=$(cat "$d/tries" 2>/dev/null || echo 0)
    [ "$n" -lt 3 ] || continue
    if [ ! -f "$d/args" ]; then echo "  after-run job $(basename "$d"): cut before it wrote its arguments - see $d/after.log"; echo 3 > "$d/tries"; continue; fi
    echo $((n + 1)) > "$d/tries"
    echo "  after-run job $(basename "$d") ($st): started again (try $((n + 1)) of 3)"
    nohup bash "$d/camp/tools/hm64_after.sh" "$d" "$(sed -n 1p "$d/args")" "$(sed -n 2p "$d/args")" "$(sed -n 3p "$d/args")" "$(sed -n 4p "$d/args")" >> "$d/after.log" 2>&1 < /dev/null &
  done
  return 0
}
self_update() {  # self_update ORDER CAMPAIGN...: between passes, a newer pool script on GitHub takes over this work loop (2026-12-01a)
  local f="$POOL/campaigns/tools/hm64_pool.sh" s
  [ "${HM64_POOL_NO_SELFUPDATE:-0}" != 1 ] && [ -f "$f" ] || return 0
  s=$(grep -m1 '^POOL_REV=' "$f" | cut -d'"' -f2 || true)
  [ -n "$s" ] && [[ "$s" > "$POOL_REV" ]] || return 0
  if ! bash -n "$f" 2>/dev/null; then echo "  (GitHub's pool script $s does not parse here: this loop stays on $POOL_REV)"; return 0; fi
  say "GitHub has a newer pool script ($s): this work loop goes on with it  ($(date '+%a %H:%M'))"
  cp "$f" "$POOL/.hm64_pool_work.sh.new" && mv "$POOL/.hm64_pool_work.sh.new" "$POOL/.hm64_pool_work.sh" || return 0
  HM64_POOL_CAF_PID=${CAF:-}; HM64_POOL_WIN_PID=${WIN:-}; HM64_POOL_WORKCOPY=1; export HM64_POOL_CAF_PID HM64_POOL_WIN_PID HM64_POOL_WORKCOPY
  gunlock; trap - EXIT
  exec bash "$POOL/.hm64_pool_work.sh" work </dev/null
}
need_when() { python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1])).get("needs_when",{}).get(sys.argv[2],""))' "$1" "$2" 2>/dev/null || true; }
# ---- 2026-12-06a the job board ------------------------------------------------------------------------------------------
machine_name() { local m; m=${HM64_MACHINE:-$(scutil --get LocalHostName 2>/dev/null || hostname -s 2>/dev/null || echo mac)}; printf '%s' "$m" | tr 'A-Z' 'a-z' | tr -c 'a-z0-9-' '-' | sed 's/--*/-/g; s/^-//; s/-$//'; }
hub_host() { [ -f "$POOL/main.txt" ] && head -n 1 "$POOL/main.txt" | tr -d '\r' || true; }
RLAB='Documents/hm64/runs/dogspots/hm64-lab'
hub_rs() { ssh -o BatchMode=yes -o ConnectTimeout=15 -o ControlMaster=auto -o ControlPath="$HOME/.ssh/hm64-cm-%C" -o ControlPersist=600 "$(hub_host)" "$@"; }
mf_hash() { ( cd "$1" 2>/dev/null && find . -type f ! -name '.DS_Store' | LC_ALL=C sort | while IFS= read -r f; do printf '%s  %s\n' "$(shasum -a 256 "$f" | cut -d' ' -f1)" "$f"; done ) | shasum -a 256 | cut -d' ' -f1; }
MF_REMOTE='find . -type f ! -name .DS_Store | LC_ALL=C sort | while IFS= read -r f; do printf "%s  %s\n" "$(shasum -a 256 "$f" | cut -d" " -f1)" "$f"; done | shasum -a 256 | cut -d" " -f1'
EMPTY_MF=e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
hub_has_cmd() {  # hub_has_cmd PATH: 0 = PATH (in the lab folder) is on the LAN hub (on the hub itself: here)
  [ -n "$(hub_host)" ] || { [ -e "$LAB/$1" ]; return $?; }
  hub_rs "test -e '$RLAB/$1'" </dev/null
}
hub_pull_cmd() { # hub_pull_cmd PATH WHENFILE [DEST]: PATH from the LAN hub once WHENFILE is there, checked by sha256 lists
  local p=$1 w=$2 dest=${3:-$1} a b t
  if [ -z "$(hub_host)" ]; then [ -e "$LAB/$w" ] && [ -e "$LAB/$dest" ]; return $?; fi
  hub_rs "test -e '$RLAB/$w'" </dev/null || { echo "  $p: not ready on the LAN hub yet ($w)"; return 1; }
  b=$(hub_rs "cd '$RLAB/$p' 2>/dev/null && { $MF_REMOTE; }" </dev/null || true)
  if [ -z "$b" ] || [ "$b" = "$EMPTY_MF" ]; then echo "  $p: not on the LAN hub"; return 1; fi
  a=""; [ ! -e "$LAB/$dest" ] || a=$(mf_hash "$LAB/$dest")
  if [ "$a" = "$b" ]; then return 0; fi
  t="$LAB/$dest.pull-$$"; rm -rf "$t"; mkdir -p "$t"
  hub_rs "cd '$RLAB/$p' && tar cf - ." </dev/null | ( cd "$t" && tar xf - ) || { rm -rf "$t"; echo "  $p: the copy from the LAN hub failed"; return 1; }
  a=$(mf_hash "$t")
  [ "$a" = "$b" ] || { rm -rf "$t"; echo "  $p: arrived damaged from the LAN hub (the sha256 lists differ)"; return 1; }
  rm -rf "${LAB:?}/$dest"; mkdir -p "$(dirname "$LAB/$dest")"; mv "$t" "$LAB/$dest"
  echo "  $p: from the LAN hub ($(du -sh "$LAB/$dest" | cut -f1))"
}
hub_push_cmd() { # hub_push_cmd PATH...: this machine's PATHs onto the LAN hub (checked by sha256 lists; the hub: nothing to do)
  local p a b T
  [ -n "$(hub_host)" ] || return 0
  for p in "$@"; do
    [ -d "$LAB/$p" ] || { echo "  $p: not here: not pushed"; return 1; }
    a=$(mf_hash "$LAB/$p")
    b=$(hub_rs "cd '$RLAB/$p' 2>/dev/null && { $MF_REMOTE; }" </dev/null || true)
    if [ "$a" = "$b" ]; then echo "  $p: the LAN hub has it already"; continue; fi
    T="$RLAB/$p.push-$(machine_name)"
    ( cd "$LAB/$p" && tar cf - . ) | hub_rs "rm -rf '$T' && mkdir -p '$T' && cd '$T' && tar xf -" || { echo "  $p: the copy to the LAN hub failed"; return 1; }
    b=$(hub_rs "cd '$T' && { $MF_REMOTE; }" </dev/null || true)
    [ "$a" = "$b" ] || { hub_rs "rm -rf '$T'" </dev/null; echo "  $p: arrived damaged on the LAN hub (the sha256 lists differ): not put in place"; return 1; }
    hub_rs "mkdir -p \"\$(dirname '$RLAB/$p')\" && rm -rf '$RLAB/$p' && mv '$T' '$RLAB/$p' && chmod -R a+rwX '$RLAB/$p' 2>/dev/null; true" </dev/null || { echo "  $p: could not be put in place on the LAN hub"; return 1; }
    echo "  $p: on the LAN hub ($(du -sh "$LAB/$p" | cut -f1))"
  done
  return 0
}
board_py() {     # board_py MODE [JOB CAMPAIGN]: the job board (pool/.board.py, written from this script)
  mkdir -p "$POOL/jb"
  if [ ! -f "$POOL/.board.py" ] || [ "$(head -n 1 "$POOL/.board.py")" != "# $POOL_REV" ]; then
    { echo "# $POOL_REV"; cat <<'PYB'
"""The job board of the HM64 lab pool (2026-12-06; embedded in hm64_pool.sh, written out to pool/.board.py).

Thomas: "if every campaign was like building a house in a whole neighbourhood, the 3 scripts would work together to pour
the concrete foundation at each build site first ... when the skid is empty they go to the next house ... at the next
job junction ... he can go himself to the very first house they did, that has dry concrete now, and begin building the
house next with the skids of wood". The job types, in this priority, each in queue order:
  dogwatch  per save: phase 1 (<L>.dw1, one bag) -> phase 3 (<L>.dw.Z7p0/Z8p0/Z7p1/Z8p1, shared) -> assembly (<L>.dwasm)
  casts     the cast lists <L>.<tag>.FD_casts_bNN (a save's lists need its phase 1)
  nutplan   casts-<name>.nutplan (one bag, once every cast list of the file is done)
  zones     the Nut-check lists gaps-<L>.A of the zones-<name> campaigns
A bag / list is runnable when it is not done, its dependencies are done, and it has a free part (or nobody opened it
yet). Everything comes from the claim files (coord.py list_status) and campaign.json "jobs" / "board".

  python3 .board.py pick    COORD CAMPAIGNS QUEUE SKIPFILE           -> "job campaign" of the first runnable, or nothing
  python3 .board.py higher  COORD CAMPAIGNS QUEUE SKIPFILE JOB CAMP  -> exit 0 if something before (JOB, CAMP) is runnable
  python3 .board.py summary COORD CAMPAIGNS QUEUE SKIPFILE           -> one line per job-board campaign (the pulse)
SKIPFILE: lines "campaign job epoch" = tried a moment ago and found nothing to do there (left out for HM64_JB_RECHECK_MIN).
"""
import json
import os
import sys
import time
from pathlib import Path

JOBS = ["dogwatch", "casts", "nutplan", "zones"]
P3 = ("Z7p0", "Z8p0", "Z7p1", "Z8p1")


def _parse(path):
    """coord.py Coord._parse: one machine's claim file."""
    st = {"list": None, "b": {}, "seen": 0.0, "redo": {}}
    try:
        lines = Path(path).read_text().splitlines()
    except OSError:
        return st
    for ln in lines:
        p = ln.split()
        try:
            if p[0] == "list":
                st["list"] = (p[1], int(p[2]), int(p[3]))
            elif p[0] in ("claim", "done", "drop"):
                st["b"][int(p[1])] = (p[0], float(p[2]))
                st["seen"] = max(st["seen"], float(p[2]))
            elif p[0] == "hb":
                st["seen"] = max(st["seen"], float(p[1]))
            elif p[0] == "redo":                         # 2026-12-06c: a part reopened (coord.py)
                st["redo"][int(p[1])] = max(st["redo"].get(int(p[1]), 0.0), float(p[2]))
                st["seen"] = max(st["seen"], float(p[2]))
        except (IndexError, ValueError):
            continue
    return st


def list_status(root, name):
    """coord.py list_status: done / held / free blocks of one shared list from its claim files alone."""
    d = Path(root) / name
    now = time.time()
    stale = 60 * float(os.environ.get("HM64_COORD_STALE_MIN", "30") or 30)
    sig, done, held = None, set(), set()
    sts = [_parse(p) for p in sorted(d.glob("*.claims"))] if d.is_dir() else []
    redo = {}
    for st in sts:
        for b, tr in st["redo"].items():
            redo[b] = max(redo.get(b, 0.0), tr)
    for st in sts:
        sig = sig or st["list"]
        alive = now - st["seen"] <= stale
        for b, (what, tc) in st["b"].items():
            if what == "done":
                if tc > redo.get(b, -1.0):               # a done older than a reopening of its part does not count
                    done.add(b)
            elif what == "claim" and alive:
                held.add(b)
    if not sig:
        return {"opened": False, "jobs": 0, "blocks": 0, "done": 0, "held": 0, "free": 0}
    nb = sig[2]
    done = {b for b in done if b < nb}
    held = {b for b in held if b < nb and b not in done}
    return {"opened": True, "jobs": sig[1], "blocks": nb, "done": len(done), "held": len(held), "free": nb - len(done) - len(held)}


def main(argv):
    mode, coord, camps, queue, skipf = argv[:5]
    cache = {}

    def st(n):
        if n not in cache:
            cache[n] = list_status(coord, n)
        return cache[n]

    def done(s):
        return s["opened"] and s["done"] >= s["blocks"]

    def free(s):
        return (not s["opened"]) or s["free"] > 0

    recheck = 60 * float(os.environ.get("HM64_JB_RECHECK_MIN", "5") or 5)
    now = time.time()
    skip = set()
    try:
        for ln in open(skipf):
            p = ln.split()
            if len(p) == 3 and now - float(p[2]) < recheck:
                skip.add((p[0], p[1]))
    except OSError:
        pass
    q = [ln.strip() for ln in open(queue) if ln.strip() and not ln.strip().startswith("#")] if os.path.exists(queue) else []
    cj = {}
    for c in q:
        p = Path(camps) / c / "campaign.json"
        try:
            j = json.load(open(p))
        except (OSError, ValueError):
            continue
        if j.get("jobs") and j.get("board"):
            cj[c] = j

    def state(job, j):
        """-> (runnable, complete, text)"""
        b = j["board"]
        if job == "dogwatch":
            labs = b.get("dogwatch", [])
            run, ndone, parts = False, 0, []
            for L in labs:
                p1, asm = st(f"{L}.dw1"), st(f"{L}.dwasm")
                p3 = [st(f"{L}.dw.{k}") for k in (b.get("dw_lists") or P3)]      # 2026-12-06d: snow wave 1 = Z8 only
                if done(asm):
                    ndone += 1
                    continue
                if not done(p1):
                    run |= free(p1)
                    parts.append("phase 1")
                elif not all(done(x) for x in p3):
                    run |= any(free(x) and not done(x) for x in p3)
                    d = sum(x["done"] for x in p3 if x["opened"]); t = sum(x["blocks"] for x in p3 if x["opened"])
                    parts.append(f"phase 3 {d}/{t} parts" + (f" ({sum(1 for x in p3 if not x['opened'])} lists not opened)" if any(not x["opened"] for x in p3) else ""))
                else:
                    run |= free(asm)
                    parts.append("assembly")
            return run, ndone == len(labs), f"dog-watch {ndone}/{len(labs)} saves" + (f" ({', '.join(parts)})" if parts else "")
        if job == "casts":
            lists = b.get("casts", [])
            run, nd, p1ok = False, 0, {}
            for n in lists:
                s = st(n)
                if done(s):
                    nd += 1
                    continue
                L = n.split(".")[0]
                if L not in p1ok:
                    p1ok[L] = done(st(f"{L}.dw1"))
                run |= p1ok[L] and free(s)
            return run, nd == len(lists), f"casts {nd}/{len(lists)} lists"
        if job == "nutplan":
            bag = b.get("nutplan", [])
            if not bag:
                return False, True, ""
            s = st(bag[0])
            if done(s):
                return False, True, "Nut plan done"
            cd = all(done(st(n)) for n in b.get("casts", []))
            return cd and free(s), False, "Nut plan " + ("to do" if cd else "after the casts")
        if job == "zones":
            lists = b.get("zones", [])
            nd = sum(1 for n in lists if done(st(n)))
            return any(free(st(n)) and not done(st(n)) for n in lists), nd == len(lists), f"zones {nd}/{len(lists)} lists"
        return False, True, ""

    order = [(job, c) for job in JOBS for c in q if c in cj and job in cj[c]["jobs"]]
    if mode == "summary":
        for c in q:
            if c not in cj:
                continue
            bits = [state(job, cj[c])[2] for job in JOBS if job in cj[c]["jobs"]]
            print(f"{c} ({cj[c].get('version', '?')}): " + "; ".join(x for x in bits if x))
        return 0
    if mode == "pick":
        for job, c in order:
            if (c, job) in skip:
                continue
            if state(job, cj[c])[0]:
                print(f"{job} {c}")
                return 0
        return 0
    if mode == "higher":
        mj, mc = argv[5], argv[6]
        for job, c in order:
            if (job, c) == (mj, mc):
                return 1
            if (c, job) in skip:
                continue
            if state(job, cj[c])[0]:
                print(f"{job} {c}")
                return 0
        return 1
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
PYB
    } > "$POOL/.board.py.tmp" && mv "$POOL/.board.py.tmp" "$POOL/.board.py"
  fi
  touch "$POOL/jb/skip.txt"
  python3 -I "$POOL/.board.py" "$1" "$LAB/results/fullday/coord" "$POOL/campaigns" "$POOL/campaigns/tools/queue.txt" "$POOL/jb/skip.txt" "${2:-}" "${3:-}"
}
pool_alive() {   # this machine's sign of life on lab-coord (2026-12-06b): coord/_pool/<machine>.claims, at most every 4 min
  local f="$LAB/results/fullday/coord/_pool/$(machine_name).claims"
  [ ! -f "$f" ] || [ -n "$(find "$f" -mmin +"${HM64_JB_ALIVE_MIN:-4}" 2>/dev/null)" ] || return 0
  mkdir -p "$(dirname "$f")" && printf 'hb %s\n' "$(date +%s)" > "$f.tmp" && mv "$f.tmp" "$f"
}
coord_once() {   # one round of the claim sync with lab-coord (the sync script of a job-board campaign in the queue)
  local c s=""
  for c in $(grep -v -E '^[[:space:]]*(#|$)' "$POOL/campaigns/tools/queue.txt" 2>/dev/null); do
    [ -f "$POOL/campaigns/$c/tools/hm64_coord_sync.sh" ] && grep -q '"board"' "$POOL/campaigns/$c/campaign.json" 2>/dev/null || continue
    s="$POOL/campaigns/$c/tools/hm64_coord_sync.sh"; break
  done
  [ -n "$s" ] || return 0
  mkdir -p "$LAB/results/fullday/coord"
  HM64_COORD_ONCE=1 bash "$s" "$LAB/results/fullday/coord" "$(machine_name)" </dev/null >/dev/null 2>&1
}
unsent_pick() {  # "JOB CAMPAIGN" this machine was cut in (closed terminal, reboot, error before the end): that job runs again
  # first, so the rows of its parts marked done get zipped and uploaded - another machine never runs a part marked done
  # again, so without this they would be missing from the tables (2026-12-06b). Empty = none.
  local f job c v n
  for f in "$POOL"/jb/unsent/*; do
    [ -f "$f" ] || continue
    read -r job c < "$f" || true
    if [ -z "${c:-}" ] || [ ! -f "$POOL/campaigns/$c/campaign.json" ] || ! is_jb "$c"; then rm -f "$f"; continue; fi
    v=$(jget "$POOL/campaigns/$c/campaign.json" version)
    n=$(grep -c "^$c@$v $job\$" "$POOL/.work_tries" || true)
    [ "$n" -lt 3 ] || continue
    echo "$job $c"; return 0
  done
  return 1
}
jb_skip() {      # jb_skip CAMPAIGN JOB [MIN]: the board leaves the job alone for HM64_JB_RECHECK_MIN (5) min, or MIN (2026-12-07a)
  local t; t=$(date +%s)
  [ -z "${3:-}" ] || t=$(awk -v t="$t" -v w="$3" -v r="${HM64_JB_RECHECK_MIN:-5}" 'BEGIN { printf "%d", t + (w - r) * 60 }')
  echo "$1 $2 $t" >> "$POOL/jb/skip.txt"; tail -n 200 "$POOL/jb/skip.txt" > "$POOL/jb/skip.txt.tmp" && mv "$POOL/jb/skip.txt.tmp" "$POOL/jb/skip.txt"
}
is_jb() { grep -q '"board"' "$POOL/campaigns/$1/campaign.json" 2>/dev/null; }
work_loop() {    # 2026-12-06a: the job board + (campaigns without a board) the old way
  local hours every t0 idle=0 pick job c v log rc t1 n hub last_sf=0 WPS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
  hours=${HM64_POOL_WORK_HOURS:-240}; every=${HM64_JB_IDLE_MIN:-2}
  hub=$(hub_host)
  if [ -n "${HM64_POOL_CAF_PID:-}" ] && kill -0 "$HM64_POOL_CAF_PID" 2>/dev/null; then CAF=$HM64_POOL_CAF_PID       # handed over by self_update
  elif [ -n "${HM64_POOL_WIN_PID:-}" ] && kill -0 "$HM64_POOL_WIN_PID" 2>/dev/null; then WIN=$HM64_POOL_WIN_PID
  elif command -v caffeinate >/dev/null 2>&1; then caffeinate -ims -w $$ & CAF=$!
  elif grep -qi microsoft /proc/version 2>/dev/null && [ -x "$WPS" ]; then "$WPS" -NoProfile -NonInteractive -EncodedCommand QQBkAGQALQBUAHkAcABlACAALQBOAGEAbQBlAHMAcABhAGMAZQAgAEgATQAgAC0ATgBhAG0AZQAgAEEAdwBhAGsAZQAgAC0ATQBlAG0AYgBlAHIARABlAGYAaQBuAGkAdABpAG8AbgAgACcAWwBEAGwAbABJAG0AcABvAHIAdAAoACIAawBlAHIAbgBlAGwAMwAyAC4AZABsAGwAIgApAF0AIABwAHUAYgBsAGkAYwAgAHMAdABhAHQAaQBjACAAZQB4AHQAZQByAG4AIAB1AGkAbgB0ACAAUwBlAHQAVABoAHIAZQBhAGQARQB4AGUAYwB1AHQAaQBvAG4AUwB0AGEAdABlACgAdQBpAG4AdAAgAGYAKQA7ACcAOwAgAFsAdgBvAGkAZABdAFsASABNAC4AQQB3AGEAawBlAF0AOgA6AFMAZQB0AFQAaAByAGUAYQBkAEUAeABlAGMAdQB0AGkAbwBuAFMAdABhAHQAZQAoAFsAdQBpAG4AdAAzADIAXQAyADEANAA3ADQAOAAzADYANAA5ACkAOwAgAHcAaABpAGwAZQAgACgAJAB0AHIAdQBlACkAIAB7ACAAUwB0AGEAcgB0AC0AUwBsAGUAZQBwACAALQBTAGUAYwBvAG4AZABzACAANgAwACAAfQA= </dev/null >/dev/null 2>&1 & WIN=$!; fi
  mkdir -p "$POOL/work-done" "$POOL/jb"; rm -f "$POOL/work.stop" "$POOL/jb/current"; [ -n "${HM64_POOL_CAF_PID:-}${HM64_POOL_WIN_PID:-}" ] || : > "$POOL/.work_tries"
  pulse_start || true
  say "work (JOB BOARD) on $(machine_name): the queue on GitHub, every job type, no direction   LAN hub: ${hub:-this machine}   pool script $POOL_REV"
  t0=$(date +%s)
  while :; do
    if [ -f "$POOL/work.stop" ]; then say "work.stop found: stopping"; break; fi
    if [ $(( ($(date +%s) - t0) / 3600 )) -ge "$hours" ]; then say "$hours h are over: stopping"; break; fi
    camp_clone
    self_update
    bg_check
    if [ -n "$hub" ] && [ $(( $(date +%s) - last_sf )) -ge 1200 ]; then
      ( HM64_POOL_BATCH=1; export HM64_POOL_BATCH; pull_lan "$hub" ) </dev/null > "$POOL/jb/sourcefiles.log" 2>&1 || echo "  (sourcefiles from the LAN hub $hub: could not fetch - see $POOL/jb/sourcefiles.log)"
      last_sf=$(date +%s)
    fi
    if legacy_pass; then idle=0; continue; fi
    pool_alive
    coord_once || echo "  (lab-coord could not be reached this time: the board is what this machine saw last)"
    pick=$(unsent_pick || true)
    [ -n "$pick" ] || pick=$(board_py pick 2>"$POOL/jb/board.err" || true)
    if [ -z "$pick" ]; then
      if [ "$idle" = 0 ]; then say "nothing runnable on the board for this machine: looking again every $every min  ($(date '+%a %H:%M'); stop: touch $POOL/work.stop)"; board_py summary 2>/dev/null | sed 's/^/    /'; idle=1; fi
      sleep "${HM64_JB_IDLE_S:-$((every * 60))}"; continue
    fi
    idle=0
    job=${pick%% *}; c=${pick#* }
    v=$(jget "$POOL/campaigns/$c/campaign.json" version)
    n=$(grep -c "^$c@$v $job\$" "$POOL/.work_tries" || true)
    if [ "$n" -ge 3 ]; then jb_skip "$c" "$job"; echo "  $job of $c: left out here after 3 errors (pool/work-$c.$job.failed-*.log)"; continue; fi
    if [ "$job" = zones ] && [ -n "$hub" ]; then
      ( HM64_POOL_BATCH=1; export HM64_POOL_BATCH; pull_lan "$hub" "$c" ) </dev/null || echo "  (could not fetch from the LAN hub $hub: going on with what is here)"
    fi
    if [ -f "$POOL/jb/unsent/$c.$job" ]; then say "board: $job of $c ($v) AGAIN - it did not reach its end here last time (cut or error): rows made here are zipped and uploaded, then it goes on  ($(date '+%a %H:%M'))"
    else say "board: $job of $c ($v)  ($(date '+%a %H:%M'))"; fi
    echo "$job $c $(date '+%m-%d %H:%M')" > "$POOL/jb/current"
    mkdir -p "$POOL/jb/unsent"; echo "$job $c" > "$POOL/jb/unsent/$c.$job"
    log="$POOL/work-$c.$job.log"; t1=$(date +%s)
    HM64_FILE_JOB=$job ${HM64_POOL_RUN_CMD:-bash "$0" run} "$c" </dev/null 2>&1 | tee "$log"      # HM64_POOL_RUN_CMD: test hook
    rc=${PIPESTATUS[0]}
    rm -f "$POOL/jb/current"
    case "$rc" in 0|5|6|7) rm -f "$POOL/jb/unsent/$c.$job" ;; esac      # the runner reached its end: its rows are zipped (2026-12-06b)
    case "$rc" in
      0) echo "  $job of $c: done here"; [ $(( $(date +%s) - t1 )) -ge 60 ] || jb_skip "$c" "$job" ;;
      5) echo "  $job of $c: skid empty (the rest is held by other machines)"; jb_skip "$c" "$job" ;;
      6) echo "  $job of $c: waiting on another machine (a foundation or its upload; looked at again in ${HM64_JB_WAIT_MIN:-20} min)"; jb_skip "$c" "$job" "${HM64_JB_WAIT_MIN:-20}" ;;
      7) echo "  $job of $c: left for work of a higher priority" ;;
      *) echo "  $job of $c stopped with an error (exit $rc; log $log)"; echo "$c@$v $job" >> "$POOL/.work_tries"; cp "$log" "$POOL/work-$c.$job.failed-$(date +%H%M%S).log" 2>/dev/null || true; jb_skip "$c" "$job" ;;
    esac
  done
  say "WORK ENDED on this machine  $(date '+%a %H:%M')"
}
legacy_pass() {  # campaigns without a board (made before 2026-12-06) that are not finished here: the old way, once each
  local c v n todo="" order rc log main
  for c in $(grep -v -E '^[[:space:]]*(#|$)' "$POOL/campaigns/tools/queue.txt" 2>/dev/null); do
    [ -f "$POOL/campaigns/$c/campaign.json" ] || continue
    is_jb "$c" && continue
    v=$(jget "$POOL/campaigns/$c/campaign.json" version)
    [ ! -f "$POOL/work-done/$c@$v" ] || continue
    n=$(grep -c "^$c@$v\$" "$POOL/.work_tries" || true)
    [ "$n" -lt 3 ] || continue
    [ ! -f "$POOL/jb/legacy-wait-$c@$v" ] || [ -n "$(find "$POOL/jb/legacy-wait-$c@$v" -mmin +5 2>/dev/null)" ] || continue
    todo="$todo $c"
  done
  [ -n "$todo" ] || return 1
  main=$(hub_host); order=bottomup; [ -n "$main" ] || order=topdown
  if [ -z "$main" ] && [ "${HM64_POOL_DW_FIRST:-1}" = 1 ]; then dw_first_pass 1 "$order" $todo; fi
  for c in $todo; do
    [ ! -f "$POOL/work.stop" ] || break
    v=$(jget "$POOL/campaigns/$c/campaign.json" version)
    say "campaign $c ($v), made before the job board: the old way ($order)"
    if [ -n "$main" ]; then
      ( HM64_POOL_BATCH=1; export HM64_POOL_BATCH; pull_lan "$main" "$c" ) </dev/null || echo "  (could not fetch from $main: going on with what is here)"
      if ! need_ready "$c"; then echo "  campaign $c: what it needs is not finished on the LAN hub yet: waiting"; touch "$POOL/jb/legacy-wait-$c@$v"; continue; fi
    fi
    log="$POOL/work-$c.log"
    ${HM64_POOL_RUN_CMD:-bash "$0" run} "$c" "$order" </dev/null 2>&1 | tee "$log"
    rc=${PIPESTATUS[0]}
    if [ "$rc" != 0 ]; then echo "  campaign $c stopped with an error (exit $rc; log $log)"; echo "$c@$v" >> "$POOL/.work_tries"; cp "$log" "$POOL/work-$c.failed-$(date +%H%M%S).log" 2>/dev/null || true
    elif grep -q "SKIPPED on this helper" "$log"; then echo "  campaign $c: part of it is waiting for the LAN hub"; touch "$POOL/jb/legacy-wait-$c@$v"
    else date '+%Y-%m-%d %H:%M' > "$POOL/work-done/$c@$v"; echo "  campaign $c: finished on this machine"; fi
  done
  return 0
}
old_work_loop() {
  local order=${1:-} explicit camps main hours every t0 pass waiting c log rc n v todo idle=0 WPS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
  case "$order" in topdown|bottomup|middleout) ;; *) die "usage: bash hm64_pool.sh work topdown|bottomup|middleout [campaign ...]" ;; esac
  shift
  explicit="$*"
  main=""; if [ -f "$POOL/main.txt" ]; then main=$(head -n 1 "$POOL/main.txt"); fi
  hours=${HM64_POOL_WORK_HOURS:-240}; every=${HM64_POOL_WORK_WAIT_MIN:-5}
  if [ -n "${HM64_POOL_CAF_PID:-}" ] && kill -0 "$HM64_POOL_CAF_PID" 2>/dev/null; then CAF=$HM64_POOL_CAF_PID       # handed over by self_update
  elif [ -n "${HM64_POOL_WIN_PID:-}" ] && kill -0 "$HM64_POOL_WIN_PID" 2>/dev/null; then WIN=$HM64_POOL_WIN_PID
  elif command -v caffeinate >/dev/null 2>&1; then caffeinate -ims -w $$ & CAF=$!
  elif grep -qi microsoft /proc/version 2>/dev/null && [ -x "$WPS" ]; then "$WPS" -NoProfile -NonInteractive -EncodedCommand QQBkAGQALQBUAHkAcABlACAALQBOAGEAbQBlAHMAcABhAGMAZQAgAEgATQAgAC0ATgBhAG0AZQAgAEEAdwBhAGsAZQAgAC0ATQBlAG0AYgBlAHIARABlAGYAaQBuAGkAdABpAG8AbgAgACcAWwBEAGwAbABJAG0AcABvAHIAdAAoACIAawBlAHIAbgBlAGwAMwAyAC4AZABsAGwAIgApAF0AIABwAHUAYgBsAGkAYwAgAHMAdABhAHQAaQBjACAAZQB4AHQAZQByAG4AIAB1AGkAbgB0ACAAUwBlAHQAVABoAHIAZQBhAGQARQB4AGUAYwB1AHQAaQBvAG4AUwB0AGEAdABlACgAdQBpAG4AdAAgAGYAKQA7ACcAOwAgAFsAdgBvAGkAZABdAFsASABNAC4AQQB3AGEAawBlAF0AOgA6AFMAZQB0AFQAaAByAGUAYQBkAEUAeABlAGMAdQB0AGkAbwBuAFMAdABhAHQAZQAoAFsAdQBpAG4AdAAzADIAXQAyADEANAA3ADQAOAAzADYANAA5ACkAOwAgAHcAaABpAGwAZQAgACgAJAB0AHIAdQBlACkAIAB7ACAAUwB0AGEAcgB0AC0AUwBsAGUAZQBwACAALQBTAGUAYwBvAG4AZABzACAANgAwACAAfQA= </dev/null >/dev/null 2>&1 & WIN=$!; fi
  mkdir -p "$POOL/work-done"; rm -f "$POOL/work.stop"; [ -n "${HM64_POOL_CAF_PID:-}${HM64_POOL_WIN_PID:-}" ] || : > "$POOL/.work_tries"
  pulse_start || true
  say "work ($order) on $(scutil --get LocalHostName 2>/dev/null || hostname -s): ${explicit:-the queue on GitHub}   main Mac: ${main:-none set (this is the main Mac, or nothing is fetched)}   pool script $POOL_REV"
  t0=$(date +%s); pass=0
  while :; do
    if [ -f "$POOL/work.stop" ]; then say "work.stop found: stopping"; break; fi
    if [ $(( ($(date +%s) - t0) / 3600 )) -ge "$hours" ]; then say "$hours h are over: stopping"; break; fi
    camp_clone
    self_update "$order" $explicit
    bg_check
    camps=$explicit
    if [ -z "$camps" ] && [ -f "$POOL/campaigns/tools/queue.txt" ]; then camps=$(grep -v -E '^[[:space:]]*(#|$)' "$POOL/campaigns/tools/queue.txt" | tr '\n' ' '); fi
    todo=""
    for c in $camps; do
      if [ ! -f "$POOL/campaigns/$c/campaign.json" ]; then echo "  (queue names $c, which is not on GitHub: left out)"; continue; fi
      v=$(jget "$POOL/campaigns/$c/campaign.json" version)
      [ ! -f "$POOL/work-done/$c@$v" ] || continue
      n=$(grep -c "^$c@$v\$" "$POOL/.work_tries" || true)
      [ "$n" -lt 3 ] || continue
      todo="$todo $c"
    done
    if [ -z "$todo" ]; then
      if [ -n "$explicit" ]; then break; fi
      if [ "$idle" = 0 ]; then say "nothing to do in the queue for this machine: looking again every $every min  ($(date '+%a %H:%M'); stop: touch $POOL/work.stop)"; idle=1; fi
      sleep $((every * 60)); continue
    fi
    idle=0; pass=$((pass + 1)); waiting=""
    if [ -z "$main" ] && [ -z "$explicit" ] && [ "${HM64_POOL_DW_FIRST:-1}" = 1 ]; then dw_first_pass "$pass" "$order" $todo; fi
    for c in $todo; do
      [ ! -f "$POOL/work.stop" ] || break
      v=$(jget "$POOL/campaigns/$c/campaign.json" version)
      say "work pass $pass: campaign $c ($v)"
      if [ -n "$main" ]; then
        ( HM64_POOL_BATCH=1; export HM64_POOL_BATCH; pull_lan "$main" "$c" ) </dev/null || echo "  (could not fetch from $main: going on with what is here)"
        if ! need_ready "$c"; then echo "  campaign $c: what it needs is not finished on the main Mac yet (its dog-watch): waiting"; waiting="$waiting $c"; continue; fi
      fi
      log="$POOL/work-$c.log"
      ${HM64_POOL_RUN_CMD:-bash "$0" run} "$c" "$order" </dev/null 2>&1 | tee "$log"      # HM64_POOL_RUN_CMD: test hook
      rc=${PIPESTATUS[0]}
      if [ "$rc" != 0 ]; then echo "  campaign $c stopped with an error (exit $rc; log $log)"; echo "$c@$v" >> "$POOL/.work_tries"; cp "$log" "$POOL/work-$c.failed-$(date +%H%M%S).log" 2>/dev/null || true; waiting="$waiting $c"
      elif grep -q "SKIPPED on this helper" "$log"; then echo "  campaign $c: part of it is waiting for the main Mac"; waiting="$waiting $c"
      else date '+%Y-%m-%d %H:%M' > "$POOL/work-done/$c@$v"; echo "  campaign $c: finished on this machine"; fi
    done
    if [ -n "$waiting" ]; then say "waiting for [$waiting ]: next pass in $every min  ($(date '+%a %H:%M'))"; sleep $((every * 60)); fi
  done
  say "WORK ENDED on this machine  $(date '+%a %H:%M')"
}
queue_edit() {   # queue_edit add|remove NAME...: the queue file in lab-campaigns/tools, everything else there kept
  local how=$1 w c; shift
  [ $# -gt 0 ] || die "usage: bash hm64_pool.sh queue-$how <campaign> ..."
  glock; camp_clone; w="$POOL/tools-out"; rm -rf "$w"; mkdir -p "$w"
  if [ -d "$POOL/campaigns/tools" ]; then ( cd "$POOL/campaigns/tools" && tar cf - --exclude MANIFEST.sha256 . ) | ( cd "$w" && tar xf - ); fi
  touch "$w/queue.txt"
  for c in "$@"; do
    if [ "$how" = add ]; then
      [ -f "$POOL/campaigns/$c/campaign.json" ] || die "no campaign '$c' on GitHub (campaign-push it first)"
      grep -q -x "$c" "$w/queue.txt" || printf '%s\n' "$c" >> "$w/queue.txt"
    else grep -v -x "$c" "$w/queue.txt" > "$w/queue.new" || true; mv "$w/queue.new" "$w/queue.txt"; fi
  done
  say "queue: $(tr '\n' ' ' < "$w/queue.txt")"
  put_folder "$w" tools; rm -rf "$w"; gunlock
}
pulse_text() {   # this machine's section
  local me now f c v q st n next="" L="$HM64_DIR/runs/dogspots"
  me=$(scutil --get LocalHostName 2>/dev/null || hostname -s); me=$(printf '%s' "$me" | tr 'A-Z' 'a-z')
  now=$(date '+%Y-%m-%d %H:%M %Z')
  echo "=== $me    reported $now    (pool script $POOL_REV)"
  if [ -d "$L/.running" ]; then echo "lab run going:   YES"; else echo "lab run going:   no"; fi
  # 2026-12-01a: ps, not pgrep (macOS pgrep leaves out the caller's ancestors: on the main Mac the pulse is a child of the work loop)
  f=$(ps ax -o command= 2>/dev/null | grep '[h]m64_pool_work.sh work' | head -n 1)
  if [ -n "$f" ]; then echo "work loop:       running (${f#*hm64_pool_work.sh }; pool script $(grep -m1 '^POOL_REV=' "$POOL/.hm64_pool_work.sh" 2>/dev/null | cut -d'"' -f2))"; else echo "work loop:       NOT running (this machine takes nothing new from the queue)"; fi
  if [ -f "$POOL/main.txt" ]; then echo "role:            job board; LAN hub: $(head -n 1 "$POOL/main.txt")"; else echo "role:            job board; this machine is the LAN hub"; fi
  if [ -f "$POOL/jb/current" ]; then echo "working on:      $(cat "$POOL/jb/current")"; fi
  if [ -f "$POOL/.board.py" ]; then echo "board, as this machine sees it:"; board_py summary 2>/dev/null | sed 's/^/    /'; echo "next for this machine: $(board_py pick 2>/dev/null || true)"; fi
  q=""; [ ! -f "$POOL/campaigns/tools/queue.txt" ] || q=$(grep -v -E '^[[:space:]]*(#|$)' "$POOL/campaigns/tools/queue.txt" | tr '\n' ' ')
  echo "queue, as this machine sees it:"
  if [ -z "$q" ]; then echo "    (empty)"; fi
  for c in $q; do
    if [ ! -f "$POOL/campaigns/$c/campaign.json" ]; then echo "    $c    NOT ON GITHUB"; continue; fi
    if is_jb "$c"; then echo "    $c ($(jget "$POOL/campaigns/$c/campaign.json" version))    on the job board"; continue; fi
    v=$(jget "$POOL/campaigns/$c/campaign.json" version); st="to do"
    n=0; [ ! -f "$POOL/.work_tries" ] || n=$(grep -c "^$c@$v\$" "$POOL/.work_tries" || true)
    if [ -f "$POOL/work-done/$c@$v" ]; then st="finished here $(cat "$POOL/work-done/$c@$v")"
    elif [ "$n" -ge 3 ]; then st="LEFT OUT here after 3 errors (see pool/work-$c.failed-*.log)"
    elif [ -f "$POOL/work-$c.log" ] && grep -q "SKIPPED on this helper" "$POOL/work-$c.log"; then st="started; part of it waits for the main Mac"; [ -n "$next" ] || next=$c
    else [ -n "$next" ] || next=$c; fi
    echo "    $c ($v)    $st"
  done
  echo "next campaign made before the job board: ${next:-nothing}"
  for f in "$POOL"/autoplan/*.status; do [ -f "$f" ] || continue; echo "pier-zone plan $(basename "$f" .status): $(cat "$f")"; done
  for f in "$POOL"/bg/*/status; do
    [ -f "$f" ] || continue; st=$(head -n 1 "$f")
    case "$st" in done*) [ -n "$(find "$f" -mmin -720 2>/dev/null)" ] || continue ;; esac
    echo "after-run $(basename "$(dirname "$f")"): $st"
    case "$st" in FAILED*) grep -h 'STOP\|another Mac pushed first\|push failed' "$(dirname "$f")/after.log" 2>/dev/null | tail -n 2 | cut -c1-200 | sed 's/^/    why: /' ;; esac
  done
  f=$(ls -t "$L"/run-*.log "$POOL"/work-*.log "$HM64_DIR"/pool-work*.log "$HM64_DIR"/pool-run.log 2>/dev/null | head -n 1)
  if [ -n "$f" ]; then
    echo "newest log: ${f#$HM64_DIR/}   (last written $(if [ "$(uname -s)" = Darwin ]; then stat -f '%Sm' -t '%H:%M' "$f" 2>/dev/null; else date -r "$f" '+%H:%M' 2>/dev/null; fi))"
    tail -n 400 "$f" | tr -d '\r' | grep -E '==>|eta |jobs left|campaign so far|waiting|skid empty|SKIPPED|STOP|NOTE|DONE|done;|finished|\[plan |\[dw\]|\[assemble\]' | tail -n 7 | cut -c1-170 | sed 's/^/    | /'
  else echo "newest log: none"; fi
  echo
}
pulse_once() {
  local me d="$POOL/pulse" i f
  me=$(scutil --get LocalHostName 2>/dev/null || hostname -s); me=$(printf '%s' "$me" | tr 'A-Z' 'a-z')
  ( camp_clone ) >/dev/null 2>&1 || true
  pulse_text > "$POOL/.pulse_me.txt" 2>/dev/null
  i=0
  while [ "$i" -lt 4 ]; do
    i=$((i + 1))
    if [ ! -d "$d/.git" ]; then rm -rf "$d"; git clone -q --single-branch --branch lab-pulse "$REMOTE" "$d" </dev/null 2>/dev/null || { rm -rf "$d"; mkdir -p "$d"; git -C "$d" init -q; git -C "$d" checkout -q --orphan lab-pulse; git -C "$d" remote add origin "$REMOTE"; }; fi
    if git -C "$d" fetch -q origin lab-pulse </dev/null 2>/dev/null; then git -C "$d" reset -q --hard origin/lab-pulse; fi
    cp "$POOL/.pulse_me.txt" "$d/$me.txt"
    {
      echo "HM64 lab pulse. Each machine reports every ${HM64_PULSE_MIN:-10} min; a section older than 30 min means that machine's"
      echo "pulse is not running (asleep, off, or never started). This file was put together $(date '+%Y-%m-%d %H:%M %Z') by $me."
      echo
      for f in "$d"/*.txt; do case "$(basename "$f")" in pulsecheck.txt) ;; *) cat "$f" ;; esac; done
    } > "$d/pulsecheck.txt"
    git -C "$d" add -A
    if git -C "$d" diff --cached --quiet; then return 0; fi
    gitc -C "$d" commit -q -m "pulse $me $(date '+%Y-%m-%d %H:%M')" || return 1
    if git -C "$d" push -q origin lab-pulse </dev/null 2>/dev/null; then return 0; fi
    sleep $((i * 3))
  done
  return 1
}
pulse_loop() {
  mkdir -p "$POOL"; echo $$ > "$POOL/.pulse.pid"
  while :; do
    pulse_once || echo "  [pulse $(date +%H:%M)] not pushed (network or key?); next try in ${HM64_PULSE_MIN:-10} min"
    [ ! -f "$POOL/pulse.stop" ] || { rm -f "$POOL/pulse.stop"; break; }
    sleep $(( ${HM64_PULSE_MIN:-10} * 60 ))
  done
}
pulse_start() {  # start the loop in the background unless one is alive (2026-12-01a: one of this script's version)
  local p="" r
  [ ! -f "$POOL/.pulse.pid" ] || p=$(cat "$POOL/.pulse.pid" 2>/dev/null)
  if [ -n "$p" ] && kill -0 "$p" 2>/dev/null; then
    r=$(grep -m1 '^POOL_REV=' "$POOL/.hm64_pool_pulse.sh" 2>/dev/null | cut -d'"' -f2)
    if [ "$r" = "$POOL_REV" ]; then return 0; fi
    kill "$p" 2>/dev/null || true; echo "  pulse: the running one is pool script ${r:-?}: replaced"
  fi
  cp "$0" "$POOL/.hm64_pool_pulse.sh"
  nohup bash "$POOL/.hm64_pool_pulse.sh" pulse-loop </dev/null >> "$POOL/pulse.log" 2>&1 &
  echo "  pulse: started (every ${HM64_PULSE_MIN:-10} min -> branch lab-pulse, pulsecheck.txt)"
}
manifest_of() { ( cd "$1" 2>/dev/null && find . -type f ! -name '.DS_Store' | sort | while IFS= read -r f; do printf '%s  %s\n' "$(shasum -a 256 "$f" | cut -d' ' -f1)" "$f"; done ); }
sync_lan() {
  local R=${1:-} name=${2:-} RL='Documents/hm64' a b n p w
  [ -n "$R" ] || die "usage: bash hm64_pool.sh sync user@other-mac [campaign]"
  mkdir -p "$HOME/.ssh"
  rs() { ssh ${HM64_POOL_BATCH:+-o BatchMode=yes} -o ConnectTimeout=15 -o ControlMaster=auto -o ControlPath="$HOME/.ssh/hm64-cm-%C" -o ControlPersist=600 "$R" "$@"; }
  say "sourcefiles: this Mac <-> $R"
  wake_first "$R"
  rs 'echo "  reached $(hostname -s)"' </dev/null || die "cannot reach $R over ssh"
  a="$POOL/.sf_here"; b="$POOL/.sf_there"; mkdir -p "$POOL" "$HM64_DIR/sourcefiles"
  manifest_of "$HM64_DIR/sourcefiles" > "$a"
  rs "mkdir -p '$RL/sourcefiles' && cd '$RL/sourcefiles' && find . -type f ! -name '.DS_Store' | sort | while IFS= read -r f; do printf '%s  %s\n' \"\$(shasum -a 256 \"\$f\" | cut -d' ' -f1)\" \"\$f\"; done" </dev/null > "$b" || die "could not list sourcefiles on $R"
  python3 -I - "$a" "$b" "$POOL/.sf_plan" <<'PY' || die "sourcefiles differ in content (see above): nothing was copied. Decide which copy is right, fix it by hand, run this again."
import sys
def L(p):
    d = {}
    for ln in open(p, encoding="utf-8", errors="replace"):
        ln = ln.rstrip("\n")
        if "  " in ln:
            h, f = ln.split("  ", 1); d[f] = h
    return d
a, b = L(sys.argv[1]), L(sys.argv[2])
clash = sorted(f for f in a if f in b and a[f] != b[f])
to, frm = sorted(f for f in a if f not in b), sorted(f for f in b if f not in a)
print(f"  same on both: {sum(1 for f in a if b.get(f) == a[f])}   only here: {len(to)}   only there: {len(frm)}   different content: {len(clash)}")
for f in clash: print(f"  DIFFERENT: {f}   here {a[f][:12]}...  there {b[f][:12]}...")
with open(sys.argv[3] + ".to", "w") as o: o.write("".join(f + "\n" for f in to))
with open(sys.argv[3] + ".from", "w") as o: o.write("".join(f + "\n" for f in frm))
sys.exit(3 if clash else 0)
PY
  if [ -s "$POOL/.sf_plan.to" ]; then ( cd "$HM64_DIR/sourcefiles" && tar cf - -T "$POOL/.sf_plan.to" ) | rs "cd '$RL/sourcefiles' && tar xf -" || die "copy to $R failed"; echo "  copied to $R: $(wc -l < "$POOL/.sf_plan.to" | tr -d ' ') files"; fi
  if [ -s "$POOL/.sf_plan.from" ]; then rs "cd '$RL/sourcefiles' && tar cf - -T -" < "$POOL/.sf_plan.from" | ( cd "$HM64_DIR/sourcefiles" && tar xf - ) || die "copy from $R failed"; echo "  copied from $R: $(wc -l < "$POOL/.sf_plan.from" | tr -d ' ') files"; fi
  [ -n "$name" ] || return 0
  camp_clone; [ -f "$POOL/campaigns/$name/campaign.json" ] || die "no campaign '$name' on GitHub"
  say "what campaign $name needs from this Mac -> $R"
  n=$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1])).get("needs",[])))' "$POOL/campaigns/$name/campaign.json")
  i=0
  while [ "$i" -lt "$n" ]; do
    p=$(jget "$POOL/campaigns/$name/campaign.json" "needs.$i"); i=$((i + 1))
    if [ ! -e "$LAB/$p" ]; then echo "  $p: not on this Mac (yet)"; continue; fi
    w=$(need_when "$POOL/campaigns/$name/campaign.json" "$p")
    if [ -n "$w" ] && [ ! -e "$LAB/$w" ]; then echo "  $p: not finished on this Mac yet ($w is not there): left alone"; continue; fi
    a=$(manifest_of "$LAB/$p" | shasum -a 256 | cut -d' ' -f1)
    b=$(rs "cd '$RL/runs/dogspots/hm64-lab/$p' 2>/dev/null && find . -type f ! -name '.DS_Store' | sort | while IFS= read -r f; do printf '%s  %s\n' \"\$(shasum -a 256 \"\$f\" | cut -d' ' -f1)\" \"\$f\"; done | shasum -a 256 | cut -d' ' -f1" </dev/null || true)
    if [ "$a" = "$b" ]; then echo "  $p: identical on both"; continue; fi
    rs "mkdir -p '$RL/runs/dogspots/hm64-lab'" </dev/null
    ( cd "$LAB" && tar cf - "$p" ) | rs "cd '$RL/runs/dogspots/hm64-lab' && tar xf -" || die "copy of $p failed"
    echo "  $p: copied ($(du -sh "$LAB/$p" | cut -f1))"
  done
}
pull_lan() {    # started on the helper: what the main Mac would push with "sync"
  local R=${1:-} name=${2:-} RL='Documents/hm64' a b n p i w
  [ -n "$R" ] || die "usage: bash hm64_pool.sh pull user@main-mac [campaign]"
  mkdir -p "$HOME/.ssh" "$POOL" "$HM64_DIR/sourcefiles"
  rs() { ssh ${HM64_POOL_BATCH:+-o BatchMode=yes} -o ConnectTimeout=15 -o ControlMaster=auto -o ControlPath="$HOME/.ssh/hm64-cm-%C" -o ControlPersist=600 "$R" "$@"; }
  say "sourcefiles: $R -> this machine (only files this machine does not have)"
  wake_first "$R"
  rs 'echo "  reached $(hostname -s)"' </dev/null || die "cannot reach $R over ssh (is Remote Login on there, is the address right?)"
  a="$POOL/.sf_here"; b="$POOL/.sf_there"
  manifest_of "$HM64_DIR/sourcefiles" > "$a"
  rs "cd '$RL/sourcefiles' && find . -type f ! -name '.DS_Store' ! -path './pool/*' | sort | while IFS= read -r f; do printf '%s  %s\n' \"\$(shasum -a 256 \"\$f\" | cut -d' ' -f1)\" \"\$f\"; done" </dev/null > "$b" || die "could not list sourcefiles on $R"
  python3 -I - "$a" "$b" "$POOL/.sf_plan" <<'PY' || die "could not compare the sourcefiles lists"
import sys
def L(p):
    d = {}
    for ln in open(p, encoding="utf-8", errors="replace"):
        ln = ln.rstrip("\n")
        if "  " in ln:
            h, f = ln.split("  ", 1); d[f] = h
    return d
a, b = L(sys.argv[1]), L(sys.argv[2])
have = set(a.values())
frm = sorted(f for f in b if f not in a and b[f] not in have)
clash = sorted(f for f in a if f in b and a[f] != b[f])
print(f"  there: {len(b)} files   already here: {sum(1 for f in b if b[f] in have)}   to fetch: {len(frm)}   same name, other content (NOT fetched): {len(clash)}")
for f in clash: print(f"  DIFFERENT: {f}")
open(sys.argv[3] + ".from", "w").write("".join(f + "\n" for f in frm))
PY
  if [ -s "$POOL/.sf_plan.from" ]; then rs "cd '$RL/sourcefiles' && tar cf - -T -" < "$POOL/.sf_plan.from" | ( cd "$HM64_DIR/sourcefiles" && tar xf - ) || die "copy from $R failed"; echo "  fetched: $(wc -l < "$POOL/.sf_plan.from" | tr -d ' ') files"; fi
  [ -n "$name" ] || return 0
  camp_clone; [ -f "$POOL/campaigns/$name/campaign.json" ] || die "no campaign '$name' on GitHub"
  say "what campaign $name needs: $R -> this machine"
  n=$(python3 -I -c 'import json,sys; print(len(json.load(open(sys.argv[1])).get("needs",[])))' "$POOL/campaigns/$name/campaign.json")
  i=0
  mkdir -p "$LAB"
  while [ "$i" -lt "$n" ]; do
    p=$(jget "$POOL/campaigns/$name/campaign.json" "needs.$i"); i=$((i + 1))
    w=$(need_when "$POOL/campaigns/$name/campaign.json" "$p")
    if [ -n "$w" ] && ! rs "test -e '$RL/runs/dogspots/hm64-lab/$w'" </dev/null; then echo "  $p: not finished on $R yet: left alone"; continue; fi
    b=$(rs "cd '$RL/runs/dogspots/hm64-lab/$p' 2>/dev/null && find . -type f ! -name '.DS_Store' | sort | while IFS= read -r f; do printf '%s  %s\n' \"\$(shasum -a 256 \"\$f\" | cut -d' ' -f1)\" \"\$f\"; done | shasum -a 256 | cut -d' ' -f1" </dev/null || true)
    if [ -z "$b" ] || [ "$b" = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" ]; then echo "  $p: not on $R"; continue; fi
    a=""; [ ! -e "$LAB/$p" ] || a=$(manifest_of "$LAB/$p" | shasum -a 256 | cut -d' ' -f1)
    if [ "$a" = "$b" ]; then echo "  $p: identical on both"; continue; fi
    rs "cd '$RL/runs/dogspots/hm64-lab' && tar cf - '$p'" </dev/null | ( cd "$LAB" && tar xf - ) || die "copy of $p failed"
    a=$(manifest_of "$LAB/$p" | shasum -a 256 | cut -d' ' -f1)
    [ "$a" = "$b" ] || die "$p arrived damaged (the two lists of sha256 differ)"
    echo "  $p: fetched and checked ($(du -sh "$LAB/$p" | cut -f1))"
  done
}
case "$CMD" in
  image-build) [ "$X86" = yes ] || die "image-build is for Linux x86-64 machines; the Macs load the ARM container (run does it)"; camp_clone; if [ "$TAG" = hm64-lab:amd64 ]; then image_build_x86; else image_build_x86_nd; fi ;;
  tools-push) [ "$X86" = no ] || die "tools-push is for the main Mac"; say "this script ($POOL_REV) -> lab-campaigns/tools"; camp_clone
    g=$(grep -m1 '^POOL_REV=' "$POOL/campaigns/tools/hm64_pool.sh" 2>/dev/null | cut -d'"' -f2 || true)     # 2026-12-01a: never push an older script over a newer one
    if [ -n "$g" ] && [[ "$g" > "$POOL_REV" ]] && [ "${HM64_POOL_FORCE:-0}" != 1 ]; then die "GitHub has a newer pool script ($g) than this one ($POOL_REV): take it first:  cp $POOL/campaigns/tools/hm64_pool.sh $0"; fi
    w="$POOL/tools-out"; rm -rf "$w"; mkdir -p "$w"; cp "$0" "$w/hm64_pool.sh"
    if [ -d "$(dirname "$0")/kit" ]; then ( cd "$(dirname "$0")" && tar cf - --exclude __pycache__ --exclude .DS_Store kit ) | ( cd "$w" && tar xf - ); echo "  with the kit"
    elif [ -d "$POOL/campaigns/tools/kit" ]; then ( cd "$POOL/campaigns/tools" && tar cf - kit ) | ( cd "$w" && tar xf - ); echo "  kit kept"; fi
    if [ $# -gt 0 ]; then for c in "$@"; do [ -f "$POOL/campaigns/$c/campaign.json" ] || die "no campaign '$c' on GitHub (campaign-push it first)"; printf '%s\n' "$c"; done > "$w/queue.txt"; echo "  queue: $*"
    elif [ -f "$POOL/campaigns/tools/queue.txt" ]; then cp "$POOL/campaigns/tools/queue.txt" "$w/queue.txt"; echo "  queue kept: $(tr '\n' ' ' < "$w/queue.txt")"; fi
    put_folder "$w" tools; rm -rf "$w" ;;
  pulse) pulse_once && cat "$POOL/pulse/pulsecheck.txt" ;;
  pulse-loop) pulse_loop ;;
  pulse-start) pulse_start ;;
  queue-add) queue_edit add "$@" ;;
  queue-remove) queue_edit remove "$@" ;;
  hub-has) hub_has_cmd "${1:?usage: hub-has PATH}" ;;
  hub-pull) hub_pull_cmd "${1:?usage: hub-pull PATH WHENFILE [DEST]}" "${2:?usage: hub-pull PATH WHENFILE [DEST]}" "${3:-}" ;;
  hub-push) [ $# -gt 0 ] || die "usage: hub-push PATH..."; hub_push_cmd "$@" ;;
  board-higher) board_py higher "${1:?usage: board-higher JOB CAMPAIGN}" "${2:?usage: board-higher JOB CAMPAIGN}" ;;
  board) camp_clone; coord_once || true; board_py summary; echo "next for this machine: $(board_py pick || true)" ;;
  queue) camp_clone; if [ -f "$POOL/campaigns/tools/queue.txt" ]; then echo "  queue: $(tr '\n' ' ' < "$POOL/campaigns/tools/queue.txt")"; else echo "  queue: (none yet)"; fi; ls "$POOL/work-done" 2>/dev/null | sed 's/^/  finished on this machine: /' ;;
  newfile) [ "$X86" = no ] || die "newfile is for the main Mac"; k="$(dirname "$0")/kit"; [ -f "$k/newfile.py" ] || die "no kit next to this script ($k)"; camp_clone; python3 -I "$k/newfile.py" --pool "$0" --hm64 "$HM64_DIR" "$@" </dev/null ;;
  set-main) [ -n "${1:-}" ] || die "usage: bash hm64_pool.sh set-main user@main-mac"; mkdir -p "$POOL"; printf '%s\n' "$1" > "$POOL/main.txt"; echo "  main Mac for this machine: $1" ;;
  work) if [ -z "${HM64_POOL_WORKCOPY:-}" ]; then mkdir -p "$POOL"; cp "$0" "$POOL/.hm64_pool_work.sh"; HM64_POOL_WORKCOPY=1; export HM64_POOL_WORKCOPY; exec bash "$POOL/.hm64_pool_work.sh" work; fi; work_loop ;;
  pull) pull_lan "$@" ;;
  image-push) [ "$X86" = no ] || die "image-push is for the main Mac (the ARM container); this machine builds its own x86 container"; image_push ;;
  base-push) base_push ;;
  campaign-push) [ -f "${1:-}/campaign.json" ] || die "usage: bash hm64_pool.sh campaign-push <folder with campaign.json>"; n=$(jget "$1/campaign.json" name); [ -n "$n" ] || die "campaign.json has no name"; say "campaign $n -> lab-campaigns"; put_folder "$1" "$n" ;;
  list) camp_clone; for d in "$POOL/campaigns"/*/; do [ -f "$d/campaign.json" ] && echo "  $(jget "$d/campaign.json" name)   $(jget "$d/campaign.json" version)   $(jget "$d/campaign.json" title)"; done ;;
  run) run_campaign "$@" ;;
  sync) sync_lan "$@" ;;
  *) sed -n '2,12p' "$0"; exit 2 ;;
esac
