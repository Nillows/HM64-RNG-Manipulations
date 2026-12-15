#!/usr/bin/env bash
# 2026-12-14c TOP-UP TO THE STANDARD (casts only): the table of the campaign casts-winter-baby-liehigh-nohorse-4f3b gets the windows it
#   still misses (d180c120:180:120:4-5 d90rare:90:40:1 d140c90rare:140:90:3), cast from that campaign's dog-watch (its phase-1 files
#   and beach savestates, on the LAN hub), same labels, same tags, same folder on lab-data. No dog-watch is run.
# 2026-12-10a: <file>-4f3b = the 08a campaign again, with the dog-watch's sprite table carried into the lab and a
#   phase 1 with job errors refused (the PC's 08a phase 1 of this file was all job errors).
# 2026-12-08a (snow fix): zigzag-4f3 dog-watch (weather sprites in the line key) + every cast frame of every line cast on
#   that line (HM64_FD_NO_DEDUPE=1); new names (<file>-4f3) so nothing mixes with the wave-1 data; no Nut plan yet.
# HM64 Power Nut lab - GAME FILE winter-baby-liehigh-nohorse-4f3b: dog lines and every cast to 120 s (generic cast runner, kit 2026-11-27).
# Made by hm64_pool.sh newfile from the saves named in file.json (sunny and / or rainy), found by sha256 in
# ~/Documents/hm64/sourcefiles (any subfolder) or ~/Downloads.
#   (Before 2026-12-06:) A. dog-watch phases 1 + 3 (the main Mac only)      B. casts: winter-baby-liehigh-nohorse-4f3b-<save>-d90 / -d140c90 / -d170c120, shared
#   C. (main Mac, after its casts) next/plan/auto_plan.py: merges every machine's casts from lab-data, builds the
#      pier-zone plan and puts the campaign zones-winter-baby-liehigh-nohorse-4f3b on GitHub and in the queue.
# Labels winter-baby-liehigh-nohorse-4f3b-lineup2-<save>-<sha8>. This is run_hm64_married_horse.sh (2026-11-27b) with the saves as parameters.
#   bash run_hm64_file.sh [any] [workers]     (2026-12-06: the first word is ignored - no direction, no main Mac)
# Env: HM64_RUN_ROOT, HM64_MARRIED_ONLY=sunny|rainy|snowy (or several), HM64_MARRIED_WAIT=0, HM64_MARRIED_SKIP_SMOKE=1, HM64_NO_AUTOPLAN=1.
# 2026-11-28 dog-watch first: HM64_FILE_DOGWATCH_ONLY=1 (the main Mac's work loop, pool script 2026-11-28a) = steps 1-3,
#   then each save's dog-watch phases 1 + 3 only (done phases are skipped), no casts, no zips, no upload, no plan: the
#   helpers take the cast blocks as soon as a save's phase 3 is done; this Mac casts in its normal pass later.
# 2026-11-28c: a helper with every save still waiting for the main Mac's dog-watch ends here with exit 0 (it failed at
#   the summary before, so the work loop left the campaign out after 3 waiting passes).
# 2026-12-01 (maintenance): (1) the cast lists read only phase-1 files of the dog-watch (zz_lines.json, Z6_lines.jsonl,
#   Z0_record.json + the beach savestates); right after phase 1 the main Mac copies them to results/dogwatch-p1/<label>
#   and every machine casts from that copy, so the helpers start when phase 1 is done instead of phase 3 (~5-10 min
#   instead of ~1-2.5 h). HM64_FILE_DOGWATCH_ONLY=p1 = phase 1 of each save only (the pool script's first pass).
#   (2) The upload to lab-data and the main Mac's Nut-check plan run in the background (tools/hm64_after.sh, own copy of
#   this folder in ~/Documents/hm64/pool/bg/), so the machine's next campaign starts at once. HM64_FILE_BG=0 = as before.
# 2026-12-04 (winter): a third save slot, snowy (weather 3: winter only), cast like rainy (every window to 120 s, the
#   Nut check after). ONLY is "both" (= sunny rainy) or the slots, space-separated (e.g. "sunny snowy").
# 2026-12-06 JOB BOARD (kit 2026-12-06a; Thomas: "remove the special-ness of my m4 ... each job type is split and
#   shared"; "they just grab whatever bag of concrete, or wood is available on the skid"): no main Mac, no direction.
#   The pool script runs this with HM64_FILE_JOB = dogwatch | casts | nutplan (all = the three in a row, by hand):
#     dogwatch  per save: phase 1 = ONE bag (<label>.dw1; whoever claims it makes it and puts the phase-1 files and
#               beach savestates on the LAN hub), phase 3 = four shared lists (<label>.dw.Z7p0 ... tools/dw_shared.py,
#               the same lists a one-machine run makes), the assembly = one bag (<label>.dwasm: every machine's phase-3
#               rows from lab-data into one dog-watch folder, uploaded and put on the LAN hub)
#     casts     per save and window: the cast lists as before (<label>.<tag>.FD_casts_bNN), from the phase-1 files
#     nutplan   one bag (casts-<name>.nutplan) once every cast list is done: next/plan/auto_plan.py
#   Every shared list: claims on lab-coord, next free parts (no direction), the rolling worker (one emulator pool per
#   list, the next parts claimed while these run); when every part left is held by another machine this run does not
#   wait: it goes on, and ends with exit 5 (skid empty). 6 = a foundation is not ready here (another machine makes it),
#   7 = left for work of a higher priority (between lists), 0 = this job of this file is done (or running here).
#   The LAN hub (the machine the others reach over ssh, pool/main.txt) holds savestates; never GitHub.
#   The pre-flight checks run once per save and campaign version on each machine (results/.preflight/).
# 2026-12-06c (kit 2026-12-06c; Thomas: "add some logic to detect when [a computer falls out of the pool] ... at the end
#   of the concrete stage and the wood stage there is a check ... for missing chunks on the github"): at the assembly and
#   at the Nut-plan bag the rows on lab-data are checked part by part (dw_shared.py reopen, fullday_campaign.py reopen);
#   a part marked done whose rows are not there, by a machine silent on lab-coord for HM64_JB_LOST_MIN (60) min, is
#   reopened and cast first by whoever is left. A sign of life goes to lab-coord every 5 min while this runs.
set -euo pipefail
say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORDER=${1:-}                         # 2026-12-06: ignored (no direction); a number here = the worker count
WORKERS=${2:-}
case "$ORDER" in ''|*[!0-9]*) ;; *) WORKERS=$ORDER ;; esac
ORDER=any
PATH="$PATH:/Applications/Docker.app/Contents/Resources/bin:/usr/local/bin:/opt/homebrew/bin"
export PATH
JOB=${HM64_FILE_JOB:-all}
case "$JOB" in all|dogwatch|casts|nutplan) ;; *) printf '\nSTOP: HM64_FILE_JOB must be dogwatch, casts, nutplan or all (got %s)\n' "$JOB" >&2; exit 1 ;; esac
POOL_SH=${HM64_POOL_SCRIPT:-}
HUB=${HM64_HUB:-}
[ -z "$HUB" ] || [ -n "$POOL_SH" ] || { printf '\nSTOP: HM64_HUB is set but HM64_POOL_SCRIPT is not (start this through hm64_pool.sh)\n' >&2; exit 1; }
CNAME=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["name"])' "$HERE/campaign.json" 2>/dev/null || echo "casts-winter-baby-liehigh-nohorse-4f3b-t180")
CVER=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["version"])' "$HERE/campaign.json" 2>/dev/null || echo "?")
MACHINE=${HM64_MACHINE:-$(scutil --get LocalHostName 2>/dev/null || hostname -s 2>/dev/null || echo mac)}
MACHINE=$(printf '%s' "$MACHINE" | tr 'A-Z' 'a-z' | tr -c 'a-z0-9-' '-' | sed 's/--*/-/g; s/^-//; s/-$//')
rev_words() { local o="" w; for w in "$@"; do o="$w $o"; done; printf '%s' "$o"; }
ROM_SHA=15c570120bfaa97b4580762f5ee5939a56ba054e696925ea81ccfa55a022d2a6
SPRING9_SHA=db2c29ace807ab980ebbc7eccad11e30e37ea3dad53113c3fb1bdc073b759d63
SUNNY_SHA=97c256500bdc1d01b2fe19e50c86c151ec7a791300f2936ff66b6dba7b5c5f03
SUNNY_ORIG_SHA=$SUNNY_SHA
RAINY_SHA=
SNOWY_SHA=55994d6f189d01baeeadd889e81ce0bd0c3ce3b98f220cd2acf6dadca1cb6599
EXP_SUNNY="weather=sunny,horse=no,married=yes,wife=karen,baby=yes,dog=beach,tile=18:23,rod=yes,season=winter,day=16"
EXP_RAINY=""
EXP_SNOWY="weather=snow,horse=no,married=yes,wife=karen,baby=yes,dog=beach,tile=18:23,rod=yes,season=winter,day=16"
ONLY=${HM64_MARRIED_ONLY:-snowy}
PRESET=${HM64_DOGSPOTS_PRESET:-dogwatch}
KIT="$HERE/hm64-fullday2-kit.tar.gz"
HM64_DIR="$HOME/Documents/hm64"
RUN_ROOT=${HM64_RUN_ROOT:-$HM64_DIR/runs}
WORK="$RUN_ROOT/dogspots"
LAB="$WORK/hm64-lab"
SRC="$HM64_DIR/sourcefiles/married"
# window  hold-to (s after READY)  last cast (s)  blocks of 40 s of cast frames  (the tag is married-<save>-<window>)
# 2026-12-14c TOP-UP: only the windows this table still misses for the standard (casts 0-120 s, followed to 180 s,
#   every line); the other windows' rows are on lab-data from the campaign casts-winter-baby-liehigh-nohorse-4f3b-t180.
WINDOWS=${HM64_MARRIED_WINDOWS:-"d180c120:180:120:4-5 d90rare:90:40:1 d140c90rare:140:90:3"}
# 2026-11-29 wave 1 (Thomas): a SUNNY save casts to 80 s only (d90 + d140c90 blocks 2-3). Casts after 80 s on a sunny
# morning gave 2-6 Nut casts per file in the four sunny files collected (0.06-0.19%) for 36-40% of a sunny cast run.
# Rainy saves keep every window (a third of the rainy Nuts come from casts after 80 s). Snowy saves (2026-12-04) too.
# 2026-11-29 wave 2 (Thomas): the pier-zone run made after the casts is the NUT CHECK (next/plan/nut_plan.py: every
# recorded Nut cast from the middle and the south of the pier end, held to the Nut), about 1/17 of the old zone run.
WINDOWS_SUNNY=${HM64_WINDOWS_SUNNY:-"d180c120:180:120:4-5 d90rare:90:40:1 d140c90rare:140:90:3"}
# 2026-12-06d SNOW WAVE 1 (Thomas 17:50: "skip phase 3 for now so we can get the pages published. lets call that wave 1
#   ... wave 3 can be that last 1%"): DW_SKIP_Z7=1 = the dog-watch's phase 3 runs its Z8 member checks only (its Z7 casts
#   are the d90 block 0 casts, cast for cast); FD_OTHER_COVER=0.99 = the cast blocks of the other lines stop at the lines
#   of 99% of mornings (the rarest 1% of lines = wave 3). Defaults: everything, as before.
DW_SKIP_Z7=${HM64_DW_SKIP_Z7:-1}
# 2026-12-14c: every dog line (1). A window whose name ends in "rare" casts only the lines an earlier wave left out
#   at FD_RARE_OF of the route weight (kit 2026-12-14c: HM64_FD_LEFT_OUT_OF).
FD_OTHER_COVER=${HM64_FD_OTHER_COVER:-1}
FD_RARE_OF=${HM64_FD_RARE_OF:-0.99}
# 2026-12-14e (Thomas 19:45): the emulator spot-check of the simulated casts is 1 in 100 for the snow top-ups (1 in 25
#   before; ~575,000 checks on snow and sunny winter, 0 different). The rows do not depend on it.
FD_SIM_VERIFY=${HM64_FD_SIM_VERIFY:-100}
if [ "$DW_SKIP_Z7" = 1 ]; then DW_P3="Z8p0 Z8p1"; else DW_P3="Z7p0 Z8p0 Z7p1 Z8p1"; fi
# 2026-12-06e: the dog-watch assembly never ran on the machines (tools/dw_shared.py's command line was refused by the
#   lab image's Python 3.11 / 3.12 with exit 2, read here as "rows missing"; the sandbox ran 3.13). Fixed in
#   dw_shared.py; a refused command line now stops loudly. The lab-data fetch of the two bag steps (assembly, Nut plan)
#   waits at most HM64_JB_LD_WAIT_MIN (5) min for this machine's own uploads, not 60 (the PC held a bag an hour).
# 2026-12-07a: an assembly attempt that only finds rows still missing zips nothing again (no upload, no lab-data commit:
#   your M4 committed ~10 times an hour from 03:00 and both helpers' uploads lost the push race until they FAILED) and
#   ends with 6 (waiting on another machine), which the board leaves alone for HM64_JB_WAIT_MIN (20) min, not 5; the
#   Nut-plan bag the same when cast rows are still missing on lab-data.
# 2026-12-07b: the two bag steps only fetch lab-data (tools/hm64_labdata.sh fetch, seconds) instead of a full upload
#   pass (10-60 min on the helpers, with the bag held); lab-data script 2026-12-07a (the push race, below the runner).
wins_of() { if [ "$1" = sunny ]; then printf '%s' "$WINDOWS_SUNNY"; else printf '%s' "$WINDOWS"; fi; }
lists_of() { local c=0 s lo hi; for s in $(wins_of "$1"); do s=${s##*:}; lo=${s%-*}; hi=${s#*-}; c=$((c + hi - lo + 1)); done; printf '%s' "$c"; }

case "$ONLY" in both) NAMES="sunny rainy" ;; *) NAMES=$ONLY ;; esac
[ -n "$NAMES" ] || die "HM64_MARRIED_ONLY must be both or one or more of sunny / rainy / snowy (got nothing)"
for n in $NAMES; do case "$n" in sunny|rainy|snowy) ;; *) die "HM64_MARRIED_ONLY must be both or one or more of sunny / rainy / snowy (got $ONLY)" ;; esac; done
sha() { shasum -a 256 "$1" | cut -d' ' -f1; }
for f in "$KIT" "$HERE/save_check.py" "$HERE/married_z0_check.py" "$HERE/save_redate.py"; do [ -f "$f" ] || die "$(basename "$f") is not next to this script ($HERE)"; done

# ---- keep the Mac awake and at full speed for as long as this script runs ----------------------------------------------
CAF=""
if command -v caffeinate >/dev/null 2>&1; then
  caffeinate -dims -w $$ &
  CAF=$!
fi
IMAGE=${HM64_LAB_IMAGE:-hm64-lab:arm64}
PLATFORM=${HM64_LAB_PLATFORM:-linux/arm64}
AS_USER=()
if [ "$(uname -s)" = Linux ]; then
  AS_USER=(--user "$(id -u):$(id -g)" -e HOME=/tmp)      # a native Linux engine: the files must stay the user's
fi
POWER_NOTE=""
if command -v pmset >/dev/null 2>&1; then
  PM=$(pmset -g 2>/dev/null || true)
  LPM=$(printf '%s\n' "$PM" | awk '$1 == "lowpowermode" {print $2; exit}')
  PWM=$(printf '%s\n' "$PM" | awk '$1 == "powermode" {print $2; exit}')
  if [ "${LPM:-0}" = 1 ] || [ "${PWM:-}" = 1 ]; then
    POWER_NOTE="WARNING: Low Power Mode is ON - the lab runs slower. Turn it off: System Settings > Energy > Energy Mode (or Low Power Mode) > Automatic or High Power. The run goes on."
  elif [ -n "${PWM:-}" ] && [ "$PWM" != 2 ]; then
    POWER_NOTE="note: Energy Mode is Automatic. High Power (System Settings > Energy > Energy Mode) keeps the M4 Pro at full clock with the fans up; optional."
  fi
fi

command -v docker >/dev/null || die "docker not found"
if ! docker info >/dev/null 2>&1; then
  open -a Docker >/dev/null 2>&1 || true
  n=0
  until docker info >/dev/null 2>&1; do
    n=$((n + 1)); [ "$n" -lt 36 ] || die "Docker is not running and did not start in 3 minutes (start Docker Desktop on this Mac's own screen)"
    sleep 5
  done
fi
for f in "$HERE/lab/tools/coord.py" "$HERE/lab/tools/jb_bag.py" "$HERE/lab/tools/dw_shared.py" "$HERE/lab/tools/pool_bench.py" "$HERE/lab/hm64/zigzag.py" "$HERE/lab/tools/zigzag_campaign.py" "$HERE/lab/hm64/data/sprite_equivalence.json" "$HERE/tools/hm64_coord_sync.sh" "$HERE/tools/hm64_parts_sync.sh"; do [ -f "$f" ] || die "$(basename "$f") is not in this package ($HERE)"; done
[ -d "$LAB" ] || die "no lab folder $LAB - this run uses the work folder of the lineup2 runs (dog-watch / cast runs)"
[ -f "$LAB/tools/zigzag_campaign.py" ] && [ -f "$LAB/experiments/zigzag_jobs.py" ] || die "$LAB has no dog-watch lab code"
grep -q '^ZZ_CODE = "zigzag-4f' "$LAB/tools/zigzag_campaign.py" || die "the lab code in $LAB is not zigzag-4f (the code of the lineup2 dog-watch run): $(grep -m1 '^ZZ_CODE' "$LAB/tools/zigzag_campaign.py" | cut -c1-60)"
grep -q "\"$PRESET\": dict(" "$LAB/tools/zigzag_campaign.py" || die "preset $PRESET is not in $LAB/tools/zigzag_campaign.py"
docker image inspect "$IMAGE" >/dev/null 2>&1 || die "the image $IMAGE is not on this machine (the pool script loads or builds it: start this through hm64_pool.sh run)"
[ -f "$LAB/data/rom/Harvest_Moon_64_USA.z64" ] || die "no ROM in $LAB/data/rom"
[ "$(sha "$LAB/data/rom/Harvest_Moon_64_USA.z64")" = "$ROM_SHA" ] || die "$LAB/data/rom/Harvest_Moon_64_USA.z64 is not the NYWE rev00 ROM (sha256)"

# ---- one lab run at a time ------------------------------------------------------------------------------------------
LOCK="$WORK/.running"
WAITED=0
while :; do
  if [ -d "$RUN_ROOT/zigzag/.running" ]; then busy="a zigzag run ($RUN_ROOT/zigzag/.running)"
  elif [ -d "$RUN_ROOT/uicheck/.running" ]; then busy="the UI consistency lab ($RUN_ROOT/uicheck/.running)"
  elif [ -d "$RUN_ROOT/uilearn/.running" ]; then busy="a learning test ($RUN_ROOT/uilearn/.running)"
  elif [ -d "$RUN_ROOT/uiwhole/.running" ]; then busy="a whole-tool test ($RUN_ROOT/uiwhole/.running)"
  elif [ -d "$RUN_ROOT/uidog/.running" ]; then busy="a dog-line UI test ($RUN_ROOT/uidog/.running)"
  elif mkdir "$LOCK" 2>/dev/null; then echo "$$" > "$LOCK/pid"; break      # pid: the pool script can tell a lock left by a cut run (2026-12-06b)
  else busy="the lab run now going ($LOCK)"
  fi
  [ "${HM64_MARRIED_WAIT:-1}" = 1 ] || die "$busy - start this one after it finishes (if none is running, delete that folder)"
  [ $((WAITED % 15)) -ne 0 ] || echo "  $(date +%H:%M) waiting for $busy to finish; this run starts by itself right after it (Ctrl-C cancels; if nothing is running, delete that folder)"
  WAITED=$((WAITED + 1)); sleep 60
done
SYNC=""; HB=""; ALIVE=""
trap 'rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || true; [ -z "${ALIVE:-}" ] || kill "$ALIVE" 2>/dev/null || true; [ -z "${HB:-}" ] || kill "$HB" 2>/dev/null || true; [ -z "${SYNC:-}" ] || kill "$SYNC" 2>/dev/null || true; [ -z "$CAF" ] || kill "$CAF" 2>/dev/null || true' EXIT
STAMP=$(date +%Y%m%d-%H%M%S)
LOG="$WORK/run-winter-baby-liehigh-nohorse-4f3b-120-$STAMP.log"
exec > >(tee -a "$LOG") 2>&1
T_ALL=$(date +%s)
say "JOB BOARD run: this machine = $MACHINE, job $JOB, campaign $CNAME ($CVER), LAN hub ${HUB:-this machine}"
say "GAME FILE winter-baby-liehigh-nohorse-4f3b, tables to 120 s: saves [$NAMES], preset $PRESET, work folder $LAB (image $IMAGE)  $(date '+%a %H:%M')"
echo "  lab code: $(grep -m1 '^ZZ_CODE' "$LAB/tools/zigzag_campaign.py" | cut -c1-80)..."
if [ -n "$CAF" ]; then echo "  keeping the Mac awake: caffeinate -dims (pid $CAF) until this script ends - display, idle, disk and system sleep held off"
else echo "  (no caffeinate on this machine: nothing keeps it awake)"; fi
[ -z "$POWER_NOTE" ] || echo "  $POWER_NOTE"
FREE_GB=$(df -Pk "$WORK" | awk 'NR==2 {print int($4 / 1048576)}')
echo "  free disk: ${FREE_GB} GB"
[ "${FREE_GB:-0}" -ge "${HM64_MARRIED_MIN_GB:-25}" ] || die "less than ${HM64_MARRIED_MIN_GB:-25} GB free on the disk of $WORK (two dog-watch state stores need a few GB each)"

say "1/7 lab files"
KX="$WORK/.marriedkit-$STAMP"; mkdir -p "$KX"
tar -xzf "$KIT" -C "$KX"
K="$KX/hm64-fullday2-kit"
[ -f "$K/experiments/fullday_jobs.py" ] && [ -f "$K/tools/fullday_campaign.py" ] && [ -f "$K/tools/fullday_report.py" ] || die "hm64-fullday2-kit.tar.gz is not complete"
for f in experiments/fullday_jobs.py tools/fullday_campaign.py tools/fullday_report.py; do
  if [ -f "$LAB/$f" ] && ! cmp -s "$K/$f" "$LAB/$f"; then echo "  note: $f in the lab differs from the kit's copy (fullday-2); the kit's copy is used"; fi
  cp "$K/$f" "$LAB/$f"
done
rm -rf "${KX:?}"
for f in save_check.py married_z0_check.py save_redate.py; do cp "$HERE/$f" "$LAB/tools/$f"; done
for f in coord.py jb_bag.py dw_shared.py; do cp "$HERE/lab/tools/$f" "$LAB/tools/$f"; done
# 2026-12-08a: the dog-watch code zigzag-4f3 (the weather sprites in the dog-line key) replaces 4f2 in this lab; sunny
#   and indoor states hash exactly as before, so every other campaign run here is unchanged.
cp "$HERE/lab/hm64/zigzag.py" "$LAB/hm64/zigzag.py"; cp "$HERE/lab/tools/zigzag_campaign.py" "$LAB/tools/zigzag_campaign.py"
grep -q '^ZZ_CODE = "zigzag-4f4' "$LAB/tools/zigzag_campaign.py" || die "the dog-watch code zigzag-4f4 did not go into $LAB"
grep -q 'HM64_FD_LEFT_OUT_OF' "$LAB/tools/fullday_campaign.py" || die "the cast kit of 2026-12-14c (the top-up plan) did not go into $LAB"
echo "  dog-watch code now: $(grep -m1 '^ZZ_CODE' "$LAB/tools/zigzag_campaign.py" | cut -c1-60)..."
# 2026-12-10a: the dog-watch reads hm64/data/sprite_equivalence.json (hm64/sprites.py); the PC's lab had none, so its
#   phase 1 made only job errors. The campaign brings its own copy.
mkdir -p "$LAB/hm64/data"
cmp -s "$HERE/lab/hm64/data/sprite_equivalence.json" "$LAB/hm64/data/sprite_equivalence.json" || cp "$HERE/lab/hm64/data/sprite_equivalence.json" "$LAB/hm64/data/sprite_equivalence.json"
[ "$(sha "$LAB/hm64/data/sprite_equivalence.json")" = 2530f44482f8b08f8f7746d282f1d0abdd5d557efbef6e67bf3efccaf8899ed3 ] || die "hm64/data/sprite_equivalence.json did not go into $LAB"
echo "  hm64/data/sprite_equivalence.json in the lab (the dog-watch's sprite table)"
mkdir -p "$LAB/results/fullday"
COORD="$LAB/results/fullday/coord"
mkdir -p "$COORD"; rm -f "$COORD/.stop" "$COORD/.sync_ok"
HM64_COORD_ONCE=1 bash "$HERE/tools/hm64_coord_sync.sh" "$COORD" "$MACHINE" </dev/null || die "cannot reach the lab-coord branch on GitHub (network, or this Mac's key ~/.ssh/hm64_github_ed25519). Without it the machines cannot share the work. Nothing was run."
bash "$HERE/tools/hm64_coord_sync.sh" "$COORD" "$MACHINE" $$ </dev/null &
SYNC=$!
ALIVE_LOOP() { while :; do mkdir -p "$COORD/_pool" && printf 'hb %s\n' "$(date +%s)" > "$COORD/_pool/$MACHINE.claims.tmp" && mv "$COORD/_pool/$MACHINE.claims.tmp" "$COORD/_pool/$MACHINE.claims"; sleep "${HM64_JB_ALIVE_S:-300}"; done; }
ALIVE_LOOP </dev/null >/dev/null 2>&1 &
ALIVE=$!      # 2026-12-06c: this machine's sign of life on lab-coord while it runs (an idle or busy machine is not "lost")
echo "  claims sync with GitHub (branch lab-coord): running (pid $SYNC)"
cp "$HERE/lab/tools/pool_bench.py" "$LAB/tools/pool_bench.py"
PARTS=""
if [ "${HM64_PARTS_EVERY_MIN:-30}" != 0 ] && [ "$JOB" != nutplan ]; then
  bash "$HERE/tools/hm64_parts_sync.sh" "$MACHINE" "$LAB" $$ "${HM64_PARTS_EVERY_MIN:-30}" "results/fullday/winter-baby-liehigh-nohorse-4f3b-*/FD_casts_b*.jsonl" "results/fullday/winter-baby-liehigh-nohorse-4f3b-*/FD1_lines.jsonl" </dev/null &
  PARTS=$!
  echo "  this Mac's result parts go to GitHub every ${HM64_PARTS_EVERY_MIN:-30} min (branch lab-parts-$MACHINE; pid $PARTS)"
fi
chmod -R u+w "$LAB/data" 2>/dev/null || true
mkdir -p "$LAB/data/saves_dogspots" "$SRC"
chmod -R a+rwX "$LAB/states" "$LAB/results" 2>/dev/null || true
S9=0
[ -f "$LAB/data/saves/Harvest_Moon_64_USA3.SaveRAM" ] && [ "$(sha "$LAB/data/saves/Harvest_Moon_64_USA3.SaveRAM")" = "$SPRING9_SHA" ] && S9=1
echo "  fullday-2 kit, save_check.py, married_z0_check.py, save_redate.py -> $LAB"

cd "$LAB"
CUR=""          # the label of the save the lab commands run on (HM64_SRAM)
lab_run() {     # lab_run [-e K=V ...] -- command: one command in the native ARM lab image, the current save as HM64_SRAM
  local envs=()
  while [ "$#" -gt 0 ] && [ "$1" != "--" ]; do envs+=("$1"); shift; done
  shift
  docker run --rm --platform "$PLATFORM" --shm-size 4g ${AS_USER[@]+"${AS_USER[@]}"} -v "$LAB:/work" -v "$LAB/data:/work/data:ro" -w /work \
    -e HM64_SRAM="/work/data/saves_dogspots/$CUR.SaveRAM" -e M64H_CPU=dynarec -e M64H_RECYCLE="${M64H_RECYCLE:-6}" \
    -e HM64_COORD_DIR=/work/results/fullday/coord -e HM64_COORD_MACHINE="$MACHINE" -e HM64_COORD_ORDER=any \
    -e HM64_COORD_NOWAIT="$( [ "$JOB" = all ] && echo 0 || echo 1 )" \
    -e HM64_COORD_CAMPAIGN="$CUR" -e HM64_COORD_BLOCKS="${HM64_COORD_BLOCKS:-50}" -e HM64_COORD_LISTS="${HM64_COORD_LISTS:-8}" \
    -e HM64_COORD_STALE_MIN="${HM64_COORD_STALE_MIN:-30}" -e HM64_JB_LOST_MIN="${HM64_JB_LOST_MIN:-60}" -e HM64_JB_STUCK_H="${HM64_JB_STUCK_H:-6}" \
    -e HM64_DW_SKIP_Z7="$DW_SKIP_Z7" -e HM64_FD_OTHER_COVER="$FD_OTHER_COVER" -e HM64_FD_NO_DEDUPE=1 -e HM64_FD_SIM_VERIFY="$FD_SIM_VERIFY" \
    ${envs[@]+"${envs[@]}"} "$IMAGE" "$@" </dev/null
}
AUTOW=0
if [ -z "$WORKERS" ]; then
  AUTOW=1
  NCPU=$(lab_run -- nproc 2>/dev/null || echo 2)
  WORKERS=$(( NCPU > 1 ? NCPU - 1 : 1 ))
  if [ "$(uname -s)" = Linux ] && [ "$NCPU" -gt 3 ] && [ "$WORKERS" -gt $((NCPU - 2)) ]; then WORKERS=$((NCPU - 2)); fi
fi
echo "  workers  $WORKERS"

# ---- 2/7 the saves -----------------------------------------------------------------------------------------------
say "2/7 the saves"
by_sha() {      # by_sha SHA: the first save file with this sha256 in sourcefiles(/married) or ~/Downloads
  local want=$1 d f
  for d in "$SRC" "$HM64_DIR/sourcefiles" "$HOME/Downloads"; do
    [ -d "$d" ] || continue
    while IFS= read -r f; do
      case "$f" in */__MACOSX/*|*/._*) continue ;; esac
      if [ "$(sha "$f")" = "$want" ]; then printf '%s\n' "$f"; return 0; fi
    done < <(find -L "$d" -maxdepth 3 -type f \( -iname '*.SaveRAM' -o -iname '*.sra' -o -iname '*.srm' -o -iname '*.sav' \) ! -path "*/runs/*" 2>/dev/null | sort)
  done
  return 1
}
from_zip() {    # the saves inside married-nohorse*.zip (Downloads / sourcefiles) -> sourcefiles/married
  local z t f n=0
  while IFS= read -r z; do
    t="$WORK/.marriedzip-$STAMP"; rm -rf "$t"; mkdir -p "$t"
    unzip -q -o "$z" -d "$t" 2>/dev/null || { rm -rf "$t"; continue; }
    while IFS= read -r f; do
      case "$(sha "$f")" in
        "$SUNNY_ORIG_SHA"|"$RAINY_SHA"|"$SNOWY_SHA") cp -n "$f" "$SRC/" 2>/dev/null || true; n=$((n + 1)) ;;
      esac
    done < <(find "$t" -type f -iname '*.SaveRAM' ! -path '*/__MACOSX/*' 2>/dev/null)
    rm -rf "$t"
    [ "$n" -eq 0 ] || echo "  took the saves out of $z -> ~/Documents/hm64/sourcefiles/married/"
  done < <(find "$HOME/Downloads" "$HM64_DIR/sourcefiles" -maxdepth 2 -type f -iname '*married*.zip' 2>/dev/null | sort)
}
# (macOS /bin/bash is 3.2: no associative arrays; one variable per save: SAVE_sunny, LABEL_rainy, ...)
put() { eval "$1_$2=\$3"; }
get() { eval "printf '%s' \"\${$1_$2:-}\""; }
ZIPDONE=0
find_save() {   # find_save SHA
  local f
  f=$(by_sha "$1") && { printf '%s\n' "$f"; return 0; }
  if [ "$ZIPDONE" = 0 ]; then ZIPDONE=1; from_zip >&2; f=$(by_sha "$1") && { printf '%s\n' "$f"; return 0; }; fi
  return 1
}
for n in $NAMES; do
  if [ "$n" = sunny ]; then
    put EXPECT $n "$EXP_SUNNY"; put WEATHER $n 1; want=$SUNNY_SHA
    f=$(find_save "$SUNNY_SHA" || true)
    if [ -z "$f" ]; then
      die "the sunny save of this campaign (sha256 ${SUNNY_SHA:0:8}...) is not in ~/Documents/hm64/sourcefiles or ~/Downloads on this machine (a helper gets it from the main Mac: hm64_pool.sh pull)"
    fi
  elif [ "$n" = rainy ]; then
    put EXPECT $n "$EXP_RAINY"; put WEATHER $n 2; want=$RAINY_SHA
    f=$(find_save "$RAINY_SHA") || die "the rainy save of this campaign (sha256 ${RAINY_SHA:0:8}...) is not in ~/Documents/hm64/sourcefiles or ~/Downloads on this machine (a helper gets it from the main Mac: hm64_pool.sh pull)"
  else
    put EXPECT $n "$EXP_SNOWY"; put WEATHER $n 3; want=$SNOWY_SHA
    f=$(find_save "$SNOWY_SHA") || die "the snowy save of this campaign (sha256 ${SNOWY_SHA:0:8}...) is not in ~/Documents/hm64/sourcefiles or ~/Downloads on this machine (a helper gets it from the main Mac: hm64_pool.sh pull)"
  fi
  s=$(sha "$f")
  [ "$s" = "$want" ] || die "internal: $f is not sha256 $want"
  put LABEL $n "winter-baby-liehigh-nohorse-4f3b-lineup2-$n-${s:0:8}"
  put SAVE $n "$f"
  put SHA $n "$s"
  CUR=$(get LABEL $n)
  case "$f" in
    "$HM64_DIR/sourcefiles/"*) ;;
    *) cp -n "$f" "$SRC/" 2>/dev/null || true
       echo "  copied to ~/Documents/hm64/sourcefiles/married/ (kept there for later runs)" ;;
  esac
  rm -f "$LAB/data/saves_dogspots/$CUR.SaveRAM"
  cp "$f" "$LAB/data/saves_dogspots/$CUR.SaveRAM"
  echo "  save     $CUR   <- $f"
  lab_run -- python3 -I tools/save_check.py "/work/data/saves_dogspots/$CUR.SaveRAM" --expect "$(get EXPECT $n)" | sed 's/^/    /' \
    || die "the save $CUR is not what this run is for (FAIL above) - nothing was run"
done

# ---- 3/7 lab health + the reference route on every save ---------------------------------------------------------------
if [ "$AUTOW" = 1 ] && [ "${HM64_POOL_BENCH:-1}" = 1 ]; then
  CUR=$(get LABEL ${NAMES%% *})
  IMG=$(docker image inspect "$IMAGE" --format '{{.Id}}' 2>/dev/null | cut -c8-19)
  mkdir -p "$HM64_DIR/pool"
  BF="$HM64_DIR/pool/bench_${IMG:-image}_${NCPU}.json"
  if [ ! -f "$BF" ]; then
    FAST=$(sysctl -n hw.perflevel0.physicalcpu 2>/dev/null || echo "$NCPU")
    say "worker benchmark: which worker count is fastest on this Mac (once per Mac and container; some minutes)"
    rm -f "$LAB/results/.pool_bench.json"
    WL="$FAST,$((NCPU - 1)),$NCPU,$((NCPU + NCPU / 3))"
    if [ "$(uname -s)" = Linux ]; then WL="$((NCPU / 2)),$((NCPU * 3 / 4)),$((NCPU - 2))"; fi     # a PC: threads, not cores, and less memory
    lab_run -- python3 tools/pool_bench.py --workers-list "$WL" --out /work/results/.pool_bench.json || echo "  (benchmark failed: the usual worker count is used)"
    [ ! -f "$LAB/results/.pool_bench.json" ] || mv "$LAB/results/.pool_bench.json" "$BF"
  fi
  if [ -f "$BF" ]; then
    BW=$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["best"])' "$BF" 2>/dev/null || true)
    case "$BW" in ''|*[!0-9]*) ;; *) WORKERS=$BW; echo "  workers  $WORKERS  (this Mac's benchmark: $BF; delete that file to measure again)" ;; esac
  fi
fi
say "3/7 lab health + each save's reference route from power-on (twice) - once per save and campaign version on this machine"
PF="$LAB/results/.preflight"; mkdir -p "$PF"
if [ "${HM64_MARRIED_SKIP_SMOKE:-0}" != 1 ] && [ "$S9" = 1 ] && [ -f "$PF/smoke-$(date +%Y%m%d)" ]; then
  echo "  lab health test: passed today already"
elif [ "${HM64_MARRIED_SKIP_SMOKE:-0}" != 1 ] && [ "$S9" = 1 ]; then
  docker run --rm --platform "$PLATFORM" --shm-size 4g ${AS_USER[@]+"${AS_USER[@]}"} -v "$LAB:/work" -v "$LAB/data:/work/data:ro" -w /work \
    "$IMAGE" bash -lc 'python3 tools/smoke_test.py' </dev/null || die "lab health test failed - see $LOG (results would not be trustworthy)"
  date '+%Y-%m-%d %H:%M' > "$PF/smoke-$(date +%Y%m%d)"
else
  echo "  lab health test skipped$( [ "$S9" = 1 ] || echo " (no Spring 9 save in $LAB/data/saves)")"
fi
for n in $NAMES; do
  CUR=$(get LABEL $n)
  if [ -f "$PF/$CUR@$CVER" ]; then echo "  $CUR: pre-flight passed on this machine $(cat "$PF/$CUR@$CVER")"; continue; fi
  echo "  $CUR:"
  lab_run -- python3 tools/married_z0_check.py --weather "$(get WEATHER $n)" || die "the pre-flight check of $CUR stopped the run (see above) - nothing was run"
  date '+%Y-%m-%d %H:%M' > "$PF/$CUR@$CVER"
done

# ---- the job board (2026-12-06): dog-watch / casts / Nut-check plan, any machine, any part ----------------------------
zz() {          # zz <stop-after or ''>: the dog-watch campaign on the current save
  lab_run -e HM64_ZZ_STORE="/work/$STORE" -e HM64_CORE_FILE=/work/results/core.json \
    -e HM64_ZZ_STOP_AFTER="$1" -e HM64_ZZ_MAX_LINES="${HM64_ZZ_MAX_LINES:-0}" -e HM64_ZZ_BITE_UNTIL= -- \
    python3 tools/zigzag_campaign.py --preset "$PRESET" --workers "$WORKERS" --out "$RES_L"
}
dwrun() {       # dwrun CMD [args]: tools/dw_shared.py on the current save (the shared phase 3)
  local c=$1; shift
  HM64_COORD_LISTS=$(set -- $DW_P3; echo $#) lab_run -e HM64_ZZ_STORE="/work/$STORE" -e HM64_ZZ_MAX_LINES="${HM64_ZZ_MAX_LINES:-0}" -e HM64_ZZ_BITE_UNTIL= -- \
    python3 tools/dw_shared.py "$c" --preset "$PRESET" --p1 "$P1" --label "$CUR" --workers "$WORKERS" "$@"
}
dwreport() { lab_run -- python3 tools/dogwatch_report.py "$1" || echo "  (dog-watch report failed - see $LOG)"; }
pack_dw() { ( cd "$LAB/results/$PRESET" && rm -f "$1" && zip -q -r "$1" "$CUR" -x "*.SaveRAM" "*.st" "*.state" "*.local" ) && echo "  zip      $1"; }
snap_p1() {     # results/dogwatch-p1/<label>: the phase-1 files every machine reads, copied once right after phase 1 (2026-12-01)
  local t f
  [ -f "$LAB/$RES_L/.done_phase1" ] && [ ! -f "$LAB/$P1/.done_phase1" ] || return 0
  t="$LAB/$P1.tmp-$$"; rm -rf "$t"; mkdir -p "$t"
  for f in zz_lines.json Z6_lines.jsonl Z0_record.json; do
    [ -s "$LAB/$RES_L/$f" ] || { rm -rf "$t"; die "phase 1 of $CUR left no $f in $LAB/$RES_L"; }
    cp "$LAB/$RES_L/$f" "$t/$f"
  done
  ( cd "$t" && for f in Z0_record.json Z6_lines.jsonl zz_lines.json; do printf '%s  %s\n' "$(sha "$f")" "$f"; done ) > "$t/MANIFEST.sha256"
  date '+%Y-%m-%d %H:%M' > "$t/.done_phase1"
  rm -rf "${LAB:?}/$P1"; mv "$t" "$LAB/$P1"
  echo "  phase-1 files: $LAB/$P1"
}
bag() { python3 -I "$LAB/tools/jb_bag.py" "$1" "$COORD" "$2" "$MACHINE" </dev/null; }
lstat() { python3 -I "$LAB/tools/jb_bag.py" status "$COORD" "$@" </dev/null; }
alldone() {     # alldone LIST...: 0 = every list named is done by some machine (opened and every block done)
  lstat "$@" | python3 -I -c 'import json,sys
r = [json.loads(l) for l in sys.stdin if l.strip()]
sys.exit(0 if r and all(x["opened"] and x["done"] >= x["blocks"] for x in r) else 1)'
}
hub_has() { if [ -z "$HUB" ]; then [ -e "$LAB/$1" ]; else bash "$POOL_SH" hub-has "$1" </dev/null >/dev/null 2>&1; fi; }
hub_pull() {    # hub_pull PATH WHENFILE [DEST]: PATH from the LAN hub once WHENFILE is there (0 = PATH is here now)
  if [ -z "$HUB" ]; then [ -e "$LAB/$2" ] && [ -e "$LAB/${3:-$1}" ]; return $?; fi
  bash "$POOL_SH" hub-pull "$1" "$2" "${3:-}" </dev/null
}
hub_push() {    # hub_push PATH...: this machine's PATHs onto the LAN hub (the hub itself: nothing to do)
  [ -n "$HUB" ] || return 0
  bash "$POOL_SH" hub-push "$@" </dev/null
}
higher() {      # 0 = work of a higher priority than this job of this campaign is free on the board (2026-12-06)
  [ -n "$POOL_SH" ] && bash "$POOL_SH" board-higher "$JOB" "$CNAME" </dev/null >/dev/null 2>&1
}
p1_here() {
  [ -f "$LAB/$P1/.done_phase1" ] && ( cd "$LAB/$P1" && shasum -a 256 -c MANIFEST.sha256 >/dev/null 2>&1 ) \
    && [ -n "$(ls "$LAB/$STORE/b" 2>/dev/null | grep '\.st$' | head -n 1)" ]
}
get_p1() {      # the phase-1 files + beach savestates of $CUR here (from the LAN hub if need be): 0 = here
  p1_here && return 0
  hub_pull "$P1" "$P1/.done_phase1" >/dev/null 2>&1 || return 1
  hub_pull "$STORE/b" "$P1/.done_phase1" >/dev/null 2>&1 || return 1
  p1_here
}
HB=""
hb_start() { ( while :; do bag hb "$1" >/dev/null 2>&1 || true; sleep "${HM64_JB_HB_S:-180}"; done ) & HB=$!; }
hb_stop() { [ -z "$HB" ] || kill "$HB" 2>/dev/null || true; HB=""; }
lists_cast() {  # lists_cast SAVE: the board's cast lists of that save (from campaign.json)
  python3 -I -c 'import json,sys; b=json.load(open(sys.argv[1])).get("board",{}); print(" ".join(x for x in b.get("casts",[]) if x.startswith(sys.argv[2] + ".")))' "$HERE/campaign.json" "$1"
}
dw_lists() { local k; for k in $DW_P3; do printf '%s ' "$1.dw.$k"; done; }      # 2026-12-06d: Z8 only in snow wave 1
push_p1() {     # this machine's phase 1 of $CUR onto the LAN hub: savestates, then the run folder, then the phase-1 files last
  # (their .done_phase1 is what the other machines wait for). The hub's run folder is never replaced once it holds a
  # phase 1: the hub may be writing its phase-3 rows there (2026-12-06, seen in the job-board test)
  [ -n "$HUB" ] || return 0
  hub_push "$STORE/b" || return 1
  if ! hub_has "$RES_L/.done_phase1"; then hub_push "$RES_L" || return 1; fi
  hub_push "$P1"
}
adopt_p1() {    # the LAN hub already has a phase 1 of $CUR: that copy is the one every machine uses (0 = it is here now)
  hub_pull "$P1" "$P1/.done_phase1" >/dev/null 2>&1 && hub_pull "$STORE/b" "$P1/.done_phase1" >/dev/null 2>&1 && p1_here
}

fd_check() {    # 2026-12-06c, the end of the casts: every window's rows on lab-data + here; parts of a machine that left the
  # pool are reopened (fullday_campaign.py reopen). Sets FDC_RC: 0 every row is there, 4 parts reopened, 5 waiting
  local n spec wn un cu bl tg R RW z k dirs rc lf
  FDC_RC=0
  for n in $NAMES; do
    CUR=$(get LABEL $n); P1="results/$PRESET-p1/$CUR"; STORE="states/$PRESET/$CUR"
    for spec in $(wins_of "$n"); do
      IFS=: read -r wn un cu bl <<< "$spec"
      lf=""; case "$wn" in *rare) lf=$FD_RARE_OF ;; esac
      tg="winter-baby-liehigh-nohorse-4f3b-$n-$wn"; R="results/fullday/$tg"; RW="results/fullday/.rows-$tg"
      rm -rf "${LAB:?}/$RW"; mkdir -p "$LAB/$RW"; dirs=""; k=0
      for z in "$HM64_DIR/lab-data/winter-baby-liehigh-nohorse-4f3b-$n"/hm64-fullday-"$tg"@*.zip; do
        [ -f "$z" ] || continue
        k=$((k + 1)); mkdir -p "$LAB/$RW/$k"
        if unzip -q -o "$z" "$tg/FD_casts_b*.jsonl" -d "$LAB/$RW/$k" 2>/dev/null && [ -d "$LAB/$RW/$k/$tg" ]; then dirs="$dirs $RW/$k/$tg"; fi
      done
      if lab_run -e HM64_ZZ_STORE="/work/$STORE" -e HM64_FD_COVER=0.90 -e HM64_FD_TAIL=240 \
           -e HM64_FD_MAX_LINES="${HM64_FD_MAX_LINES:-0}" -e HM64_FD_MAX_CASTS="${HM64_FD_MAX_CASTS:-0}" \
           -e HM64_FD_UNTIL="$un" -e HM64_FD_CAST_UNTIL="$cu" -e HM64_FD_LEFT_OUT_OF="$lf" -e HM64_FD_ANY_DOG=0 -e HM64_ZZ_TEST_DOG= -- \
           python3 tools/fullday_campaign.py --src "$P1" --out "$R" --workers "$WORKERS" reopen --blocks "$bl" --rows $dirs; then rc=0; else rc=$?; fi
      rm -rf "${LAB:?}/$RW"
      case "$rc" in
        0) ;;
        4) FDC_RC=4 ;;
        5) [ "$FDC_RC" = 4 ] || FDC_RC=5 ;;
        *) [ "$FDC_RC" = 4 ] || FDC_RC=5; echo "  (the check of $tg stopped with exit $rc - see $LOG)" ;;
      esac
    done
  done
}
SKID=0; BLOCKED=0; YIELD=0; WORKED=0
note_rc() {     # note_rc RC WHAT: 0 done, 5 skid empty, 6 blocked, 7 yield; anything else stops the run
  case "$1" in
    0) ;;
    5) SKID=1; echo "  $2: skid empty (every part left is held by another machine)" ;;
    6) BLOCKED=1; echo "  $2: waiting on another machine (its foundation is not ready here yet)" ;;
    7) YIELD=1 ;;
    *) die "$2 stopped (exit $1) - see $LOG (the same job runs it again)" ;;
  esac
}

z6_ok() {       # z6_ok DIR: 0 = DIR/Z6_lines.jsonl has rows and none of them is a job error (2026-12-10a)
  local f="$LAB/$1/Z6_lines.jsonl" n e
  [ -s "$f" ] || { echo "  $1/Z6_lines.jsonl is missing or empty"; return 1; }
  n=$(grep -c . "$f" || true); e=$(grep -c '"_error":' "$f" || true)
  [ "${e:-0}" = 0 ] || { echo "  $1/Z6_lines.jsonl: $e of $n rows are job errors, e.g.: $(grep -m1 -o '[A-Z][A-Za-z]*Error: [^\\]*' "$f" | head -n 1 | cut -c1-160)"; return 1; }
  return 0
}
dw_p1() {       # the dog-watch's phase 1 of $CUR (one bag): 0 done, 6 blocked
  local st T0
  if p1_here; then
    if ! alldone "$CUR.dw1"; then
      if [ -n "$HUB" ]; then
        if hub_has "$P1/.done_phase1"; then adopt_p1 || return 6; else push_p1 || return 6; fi
      fi
      bag done "$CUR.dw1"
    fi
    return 0
  fi
  if get_p1; then bag done "$CUR.dw1"; echo "  [$CUR] phase 1: from the LAN hub"; return 0; fi
  st=$(bag claim "$CUR.dw1")
  case "$st" in
    done) echo "  [$CUR] phase 1: done by another machine, not on the LAN hub yet"; return 6 ;;
    held) echo "  [$CUR] phase 1: another machine is making it"; return 6 ;;
  esac
  say "[$CUR] dog-watch phase 1: route recipe + dog lines + what the dog shows after READY ($(date '+%a %H:%M'))"
  WORKED=1; T0=$(date +%s)
  hb_start "$CUR.dw1"
  if [ ! -f "$LAB/$RES_L/.done_phase1" ]; then
    if ! zz Z6; then hb_stop; bag drop "$CUR.dw1"; die "phase 1 of $CUR stopped - see $LAB/$RES_L/ZIGZAG.md and $LOG (the job board runs it again)"; fi
    if ! z6_ok "$RES_L"; then
      hb_stop; bag drop "$CUR.dw1"; mv "$LAB/$RES_L" "$LAB/$RES_L.bad-$STAMP"
      die "phase 1 of $CUR made job errors (above): set aside as $RES_L.bad-$STAMP and NOT marked done; the job board runs it again. Tell Claude."
    fi
    touch "$LAB/$RES_L/.done_phase1"
    dwreport "$RES_L"
  fi
  snap_p1
  NST=$(ls "$LAB/$STORE/b" 2>/dev/null | grep -c '\.st$' || true)
  [ "${NST:-0}" -gt 0 ] || { hb_stop; bag drop "$CUR.dw1"; die "the dog-watch run of $CUR left no beach savestates in $LAB/$STORE/b - the lines cannot be replayed"; }
  if [ -n "$HUB" ] && hub_has "$P1/.done_phase1"; then
    hb_stop
    if adopt_p1; then bag done "$CUR.dw1"; echo "  [$CUR] phase 1 done here, but another machine's reached the LAN hub first: that one is used"; return 0; fi
    bag drop "$CUR.dw1"; echo "  [$CUR] phase 1: the LAN hub's copy could not be fetched (see above): the bag is given back"; return 6
  fi
  if ! push_p1; then hb_stop; bag drop "$CUR.dw1"; echo "  [$CUR] phase 1 done here but NOT on the LAN hub (see above): the bag is given back"; return 6; fi
  hb_stop
  bag done "$CUR.dw1"
  echo "  [$CUR] phase 1 done ($(( ($(date +%s) - T0) / 60 )) min, $NST beach savestates)$( [ -z "$HUB" ] || echo ', on the LAN hub')"
  return 0
}
ld_fetch() {     # 2026-12-07b: a bag step only READS lab-data - fetch it (seconds), no upload pass while the bag is held
  local s="$HERE/tools/hm64_labdata.sh" a=fetch r     # the campaign's copy; one older than 2026-12-07a has no "fetch":
  [ -f "$s" ] || s="$HM64_DIR/tools/hm64_labdata.sh"  #   it does its full pass, as before
  r=$(grep -m1 '^LABDATA_REV=' "$s" 2>/dev/null | cut -d'"' -f2)
  [[ "$r" > "2026-12-07" ]] || a=""
  HM64_LABDATA_LOCK_WAIT_MIN=${HM64_JB_LD_WAIT_MIN:-5} bash "$s" $a </dev/null >/dev/null 2>&1
}
pack_dwc() {     # this machine's phase-3 rows of $CUR -> $SEND (uploaded to lab-data by the after-run job)
  # pack_dwc again = only if the rows changed since this machine last packed them (2026-12-07a: every assembly attempt
  # zipped the same rows again, so each attempt uploaded to lab-data - ~10 commits an hour from your M4, and the helpers'
  # slower uploads lost the push race every time; the earlier zip stays in its run folder and goes up with any upload)
  [ -s "$LAB/$RES_L/Z7_casts.jsonl" ] || [ -s "$LAB/$RES_L/Z8_members.jsonl" ] || return 0
  local sig
  sig=$(cat "$LAB/$RES_L/Z7_casts.jsonl" "$LAB/$RES_L/Z8_members.jsonl" 2>/dev/null | cksum | tr -s ' ' '-')
  if [ "${1:-}" = again ] && [ "$(cat "$LAB/$RES_L/.dwc_packed" 2>/dev/null)" = "$sig" ]; then return 0; fi
  mkdir -p "$SEND"
  ( cd "$LAB/results/$PRESET" && rm -f "$SEND/hm64-dwcasts-$CUR@$MACHINE.zip" && \
    zip -q -9 "$SEND/hm64-dwcasts-$CUR@$MACHINE.zip" $( [ -s "$CUR/Z7_casts.jsonl" ] && echo "$CUR/Z7_casts.jsonl" ) $( [ -s "$CUR/Z8_members.jsonl" ] && echo "$CUR/Z8_members.jsonl" ) ) \
    && echo "$sig" > "$LAB/$RES_L/.dwc_packed" \
    && echo "  this machine's phase-3 rows: $SEND/hm64-dwcasts-$CUR@$MACHINE.zip" || echo "  (zip of the phase-3 rows failed)"
}
hub_rows() {     # a save whose phase 3 the LAN hub began as a one-machine run (before the job board): its rows so far
  # come here once, so this machine's start announces the parts they finish and skips the jobs they hold, instead of
  # casting them again (2026-12-06b; the assembly leaves duplicate rows out)
  local T="results/$PRESET/.hubrows-$CUR" f
  [ -n "$HUB" ] && [ ! -s "$LAB/$RES_L/Z7_casts.jsonl" ] && [ ! -s "$LAB/$RES_L/Z8_members.jsonl" ] || return 0
  hub_has "$RES_L/Z7_casts.jsonl" || return 0
  rm -rf "${LAB:?}/$T"
  if hub_pull "$RES_L" "$RES_L/.done_phase1" "$T" >/dev/null 2>&1; then
    mkdir -p "$LAB/$RES_L"
    for f in Z7_casts.jsonl Z8_members.jsonl; do [ ! -s "$LAB/$T/$f" ] || cp "$LAB/$T/$f" "$LAB/$RES_L/$f"; done
    echo "  [$CUR] the LAN hub's phase-3 rows so far: $(cat "$LAB/$RES_L"/Z*_*.jsonl 2>/dev/null | wc -l | tr -d ' ') (their parts are not cast again here)"
  fi
  rm -rf "${LAB:?}/$T"
}
dw_p3() {       # the dog-watch's phase 3 of $CUR (shared lists): 0 done, 5 skid empty, 6 blocked
  local rc
  if alldone $(dw_lists "$CUR"); then
    # the lists are done: rows made here before a cut (closed terminal, reboot) still go up, or the assembly would miss
    # them - another machine never runs a part marked done again (2026-12-06b)
    [ -f "$LAB/$RES_L/.done_phase3" ] || alldone "$CUR.dwasm" || pack_dwc again
    return 0
  fi
  if [ -f "$LAB/$RES_L/.done_phase3" ] || hub_has "$RES_L/.done_phase3"; then
    echo "  [$CUR] phase 3 is already complete (a whole dog-watch run): its lists are marked done"
    dwrun markdone >/dev/null || die "marking phase 3 of $CUR done failed"
    bag done "$CUR.dwasm"
    return 0
  fi
  get_p1 || return 6
  hub_rows
  say "[$CUR] dog-watch phase 3 (shared): Lucky Timer cast tables, every game frame 0.1-40 s, every bite to 90 s ($(date '+%a %H:%M'))"
  WORKED=1
  if dwrun casts --out "$RES_L"; then rc=0; else rc=$?; fi
  pack_dwc
  case "$rc" in 0|5) return "$rc" ;; *) die "phase 3 of $CUR stopped with job errors (exit $rc) - see $LOG (the job board runs the failed jobs again)" ;; esac
}
dw_asm() {      # every machine's phase-3 rows of $CUR into one dog-watch folder (one bag): 0 done, 5 not yet, 6 rows awaited
  local st A rc z d n=0 parts=""
  alldone "$CUR.dwasm" && return 0
  alldone $(dw_lists "$CUR") || return 5
  st=$(bag claim "$CUR.dwasm")
  case "$st" in done) return 0 ;; held) return 5 ;; esac
  say "[$CUR] dog-watch assembly: every machine's phase-3 rows into one folder ($(date '+%a %H:%M'))"
  WORKED=1
  hb_start "$CUR.dwasm"
  A="results/$PRESET/.asm-$CUR"; rm -rf "${LAB:?}/$A" "$LAB/results/$PRESET/.parts-$CUR"
  if [ -f "$LAB/$RES_L/.done_phase1" ] && [ -s "$LAB/$RES_L/Z6_lines.jsonl" ]; then cp -a "$LAB/$RES_L" "$LAB/$A"
  elif ! hub_pull "$RES_L" "$RES_L/.done_phase1" "$A" >/dev/null; then hb_stop; bag drop "$CUR.dwasm"; echo "  [$CUR] the phase-1 folder is not on the LAN hub: the bag is given back"; return 5; fi
  rm -f "$LAB/$A/.done_phase3"
  LDOK=0
  if [ "${HM64_MARRIED_NO_UPLOAD:-0}" != 1 ] && [ -f "$HM64_DIR/tools/hm64_labdata.sh" ]; then
    if ld_fetch; then LDOK=1
    else echo "  (lab-data fetch failed or busy with this machine's uploads: the parts here are used)"; fi
  fi
  for z in "$HM64_DIR"/lab-data/*/hm64-dwcasts-"$CUR"@*.zip "$RUN_ROOT"/*/hm64-dwcasts-"$CUR"@*.zip; do
    [ -f "$z" ] || continue
    n=$((n + 1)); d="$LAB/results/$PRESET/.parts-$CUR/$n"; mkdir -p "$d"
    unzip -q -o "$z" -d "$d" && [ -d "$d/$CUR" ] && parts="$parts results/$PRESET/.parts-$CUR/$n/$CUR"
  done
  if [ -s "$LAB/$RES_L/Z7_casts.jsonl" ] || [ -s "$LAB/$RES_L/Z8_members.jsonl" ]; then parts="$parts $RES_L"; fi   # 12-06d: Z8 only too
  if dwrun assemble --out "$A" $parts; then rc=0; else rc=$?; fi
  rrc=0
  if [ "$rc" = 2 ] && [ "$LDOK" = 1 ]; then       # 2026-12-06c: rows missing - parts of a machine that left the pool?
    if dwrun reopen --out "$A" $parts; then rrc=0; else rrc=$?; fi
  fi
  rm -rf "$LAB/results/$PRESET/.parts-$CUR"
  if [ "$rc" = 2 ]; then
    hb_stop; bag drop "$CUR.dwasm"; rm -rf "${LAB:?}/$A"
    if [ "$rrc" = 4 ]; then echo "  [$CUR] parts whose rows never reached lab-data (a machine that left the pool, or an upload missing for ${HM64_JB_STUCK_H:-6} h) were REOPENED: every machine casts them first, then the assembly runs again"; return 5; fi
    echo "  [$CUR] not every machine's rows are on lab-data yet: the assembly is tried again later"
    return 6        # 2026-12-07a: waiting on another machine's upload - the board waits longer before trying again
  fi
  [ "$rc" = 0 ] || { hb_stop; bag drop "$CUR.dwasm"; die "the assembly of $CUR stopped (exit $rc: rows that differ between machines?) - see $LOG. Tell Claude."; }
  touch "$LAB/$A/.done_phase1" "$LAB/$A/.done_phase3"
  dwreport "$A"
  for f in zz_lines.json Z6_lines.jsonl Z0_record.json; do
    cmp -s "$LAB/$P1/$f" "$LAB/$A/$f" || { hb_stop; bag drop "$CUR.dwasm"; die "$f of $CUR in the assembled folder is not the phase-1 file every machine cast from. Tell Claude."; }
  done
  if [ -d "$LAB/$RES_L" ]; then rm -rf "$LAB/$RES_L.part-$STAMP"; mv "$LAB/$RES_L" "$LAB/$RES_L.part-$STAMP"; fi
  mv "$LAB/$A" "$LAB/$RES_L"
  mkdir -p "$SEND"; pack_dw "$SEND/hm64-dogwatch-$CUR.zip" || echo "  (zip of the dog-watch failed)"
  hub_push "$RES_L" || echo "  (the assembled dog-watch is not on the LAN hub yet: the Nut check needs it there - pushed again on the next pass)"
  hb_stop
  bag done "$CUR.dwasm"
  echo "  [$CUR] dog-watch assembled: $LAB/$RES_L (this machine's own part kept in $RES_L.part-$STAMP)"
  return 0
}
fd_window() {   # fd_window TAG UNTIL CUNTIL BLOCKS: one window's cast lists (shared): sets FDW_RC (0 / 5 / 7)
  local TAG=$1 UNTIL=$2 CUNTIL=$3 BLOCKS=$4 RES="results/fullday/$1" NB LIST B BB T0 rc LEFTOF=""
  case "$TAG" in *rare) LEFTOF=$FD_RARE_OF ;; esac
  local CAMP="python3 tools/fullday_campaign.py --src $P1 --out $RES --workers $WORKERS" RSRC=$P1
  FDW_RC=0
  [ ! -f "$LAB/$RES_L/Z7_casts.jsonl" ] || RSRC=$RES_L      # the report compares with the dog-watch's own casts where they are here
  fdrun() {
    lab_run -e HM64_ZZ_STORE="/work/$STORE" -e HM64_FD_COVER=0.90 -e HM64_FD_TAIL=240 \
      -e HM64_FD_MAX_LINES="${HM64_FD_MAX_LINES:-0}" -e HM64_FD_MAX_CASTS="${HM64_FD_MAX_CASTS:-0}" \
      -e HM64_FD_UNTIL="$UNTIL" -e HM64_FD_CAST_UNTIL="$CUNTIL" -e HM64_FD_LEFT_OUT_OF="$LEFTOF" -e HM64_FD_ANY_DOG=0 -e HM64_ZZ_TEST_DOG= -- "$@"
  }
  fdreport() {
    fdrun python3 tools/fullday_report.py --src "$RSRC" --out "$RES" > "$LAB/$RES/report.log" 2>&1 || echo "  (report failed - see $LAB/$RES/report.log)"
    cp "$LOG" "$LAB/$RES/run-winter-baby-liehigh-nohorse-4f3b-120-$STAMP.log" 2>/dev/null || true
  }
  mkdir -p "$LAB/$RES"
  if [ -f "$LAB/$RES/.limits" ] && [ "$(cat "$LAB/$RES/.limits")" != "$UNTIL $CUNTIL" ]; then die "results/fullday/$TAG was made with other limits ($(cat "$LAB/$RES/.limits"))"; fi
  if [ -f "$LAB/$RES/.save" ] && [ "$(cat "$LAB/$RES/.save")" != "$CUR" ]; then die "results/fullday/$TAG was made on another save ($(cat "$LAB/$RES/.save"))"; fi
  case "$BLOCKS" in *-*) LIST=$(seq "${BLOCKS%-*}" "${BLOCKS#*-}");; *) LIST=$BLOCKS;; esac
  local names="" all=yes
  for B in $LIST; do names="$names $CUR.$TAG.FD_casts_b$(printf '%02d' "$B")"; done
  if alldone $names; then return 0; fi
  echo "$UNTIL $CUNTIL" > "$LAB/$RES/.limits"
  echo "$CUR" > "$LAB/$RES/.save"
  chmod -R a+rwX "$LAB/results/fullday" 2>/dev/null || true
  say "$TAG: casts to $CUNTIL s, everything to $UNTIL s after READY, blocks $BLOCKS  ($(date '+%a %H:%M'))"
  z6_ok "$P1" || die "$TAG: the phase-1 files of $CUR hold job errors, so no line can be cast. Nothing was cast. Tell Claude."
  if [ -f "$LAB/$RES/.done_lines" ]; then echo "  lines: done before"
  else
    fdrun $CAMP lines || die "$TAG: the lines stage stopped - see above and $LOG. Nothing was cast."
    touch "$LAB/$RES/.done_lines"
  fi
  fdrun $CAMP plan >/dev/null || die "$TAG: no plan - see $LOG"
  NB=$(fdrun $CAMP nblocks | tail -1)
  case "$NB" in ''|*[!0-9]*) die "$TAG: could not read the number of blocks ($NB)";; esac
  for B in $LIST; do
    BB=$(printf '%02d' "$B")
    if [ "$B" -ge "$NB" ]; then bag empty "$CUR.$TAG.FD_casts_b$BB"; echo "  block $B: the plan has only $NB blocks (marked empty)"; continue; fi
    alldone "$CUR.$TAG.FD_casts_b$BB" && continue
    say "$TAG block $B of $((NB - 1))  ($(date '+%a %H:%M'))"
    WORKED=1; T0=$(date +%s)
    if fdrun $CAMP block "$B"; then rc=0; else rc=$?; fi
    case "$rc" in
      0) touch "$LAB/$RES/.done_b$BB"; echo "  block $B done in $(( ($(date +%s) - T0) / 60 )) min" ;;
      5) FDW_RC=5; echo "  block $B: skid empty after $(( ($(date +%s) - T0) / 60 )) min (the rest is held by other machines)" ;;
      *) die "$TAG block $B stopped with job errors - see $LOG (the job board runs the failed jobs again)" ;;
    esac
    if higher; then FDW_RC=7; echo "  work of a higher priority is free on the board: going there"; break; fi
  done
  fdreport
}
pack_fd() {     # this machine's rows of every window of $CUR -> $SEND (uploaded to lab-data by the after-run job)
  local spec tg
  mkdir -p "$SEND"
  for spec in $(wins_of "$1"); do
    tg="winter-baby-liehigh-nohorse-4f3b-$1-${spec%%:*}"
    [ -n "$(ls "$LAB/results/fullday/$tg"/FD_casts_b*.jsonl 2>/dev/null | head -n 1)" ] || continue
    ( cd "$LAB/results/fullday" && rm -f "$SEND/hm64-fullday-$tg@$MACHINE.zip" && zip -q -9 -r "$SEND/hm64-fullday-$tg@$MACHINE.zip" "$tg" -x "*.SaveRAM" "*.st" "*.state" ) || echo "  (zip of $tg failed)"
  done
}

SEND="$RUN_ROOT/hm64-winter-baby-liehigh-nohorse-4f3b-120-$STAMP"
for n in $NAMES; do
  CUR=$(get LABEL $n)
  RES_L="results/$PRESET/$CUR"
  P1="results/$PRESET-p1/$CUR"
  STORE="states/$PRESET/$CUR"
  mkdir -p "$LAB/results/$PRESET" "$LAB/results/$PRESET-p1" "$LAB/states/$PRESET"
  [ "$YIELD" = 0 ] || break
  if [ "$JOB" = dogwatch ] || [ "$JOB" = all ]; then
    if dw_p1; then rc=0; else rc=$?; fi
    note_rc "$rc" "[$CUR] dog-watch phase 1"
    [ "$rc" = 0 ] || continue
    if dw_p3; then rc=0; else rc=$?; fi
    note_rc "$rc" "[$CUR] dog-watch phase 3"
    if [ "$rc" = 0 ]; then
      if dw_asm; then rc=0; else rc=$?; fi
      note_rc "$rc" "[$CUR] dog-watch assembly"
    fi
  fi
  if [ "$JOB" = casts ] || [ "$JOB" = all ]; then
    if ! get_p1; then note_rc 6 "[$CUR] casts"; continue; fi
    HM64_COORD_LISTS=$(lists_of "$n")
    for spec in $(wins_of "$n"); do
      IFS=: read -r wn un cu bl <<< "$spec"
      fd_window "winter-baby-liehigh-nohorse-4f3b-$n-$wn" "$un" "$cu" "$bl"
      note_rc "$FDW_RC" "[$CUR] casts $wn"
      [ "$YIELD" = 0 ] || break
    done
    pack_fd "$n"
  fi
done

if [ "$JOB" = nutplan ]; then
  ALL=""
  for n in $NAMES; do ALL="$ALL $(lists_cast "$(get LABEL $n)")"; done
  if ! alldone $ALL; then note_rc 6 "the Nut-check plan (the casts of this file are not all done yet)"
  else
    st=$(bag claim "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan")
    case "$st" in
      done) ;;
      held) note_rc 5 "the Nut-check plan" ;;
      run)
        WORKED=1
        hb_start "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"
        for n in $NAMES; do
          CUR=$(get LABEL $n); P1="results/$PRESET-p1/$CUR"; STORE="states/$PRESET/$CUR"; RES_L="results/$PRESET/$CUR"
          get_p1 || { hb_stop; bag drop "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"; die "the phase-1 files of $CUR are not here and not on the LAN hub"; }
          for spec in $(wins_of "$n"); do       # the plan reads every window's FD1 lines here: make them where missing
            IFS=: read -r wn un cu bl <<< "$spec"
            R="results/fullday/winter-baby-liehigh-nohorse-4f3b-$n-$wn"
            if [ ! -f "$LAB/$R/.done_lines" ]; then
              mkdir -p "$LAB/$R"; echo "$un $cu" > "$LAB/$R/.limits"; echo "$CUR" > "$LAB/$R/.save"
              lab_run -e HM64_ZZ_STORE="/work/$STORE" -e HM64_FD_COVER=0.90 -e HM64_FD_TAIL=240 -e HM64_FD_UNTIL="$un" -e HM64_FD_CAST_UNTIL="$cu" -e HM64_FD_ANY_DOG=0 -e HM64_ZZ_TEST_DOG= -- \
                python3 tools/fullday_campaign.py --src "$P1" --out "$R" --workers "$WORKERS" lines || { hb_stop; bag drop "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"; die "the FD1 lines of $R stopped"; }
              touch "$LAB/$R/.done_lines"
            fi
          done
        done
        FDC_RC=0
        if [ "${HM64_MARRIED_NO_UPLOAD:-0}" != 1 ] && [ -f "$HM64_DIR/tools/hm64_labdata.sh" ]; then
          if ld_fetch; then fd_check
          else FDC_RC=5; echo "  (lab-data could not be fetched: the casts are checked on the next try)"; fi
        fi
        if [ "$FDC_RC" != 0 ]; then
          hb_stop; bag drop "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"
          if [ "$FDC_RC" = 4 ]; then echo "  cast parts whose rows never reached lab-data (a machine that left the pool, or an upload missing for ${HM64_JB_STUCK_H:-6} h) were REOPENED: every machine casts them first, then the Nut plan"; note_rc 5 "the Nut-check plan"
          else echo "  not every machine's cast rows are on lab-data yet: the Nut plan is tried again later"; note_rc 6 "the Nut-check plan"; fi   # 2026-12-07a: 6 = 20 min
        else
        say "C. the pier-zone Nut check: the plan (every machine's casts from lab-data), then the campaign zones-winter-baby-liehigh-nohorse-4f3b on GitHub and in the queue"
        if python3 -I "$HERE/next/plan/auto_plan.py" --campaign "$HERE" --lab "$LAB" --hm64 "$HM64_DIR" --names "$NAMES" --pool "$POOL_SH" --wait-hours "${HM64_JB_PLAN_WAIT_H:-0.5}" </dev/null; then
          hb_stop; bag done "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"
        else
          hb_stop; bag drop "casts-winter-baby-liehigh-nohorse-4f3b-t180.nutplan"; note_rc 6 "the Nut-check plan (not every machine's casts are on lab-data yet; tried again later)"
        fi
        fi ;;
    esac
  fi
fi

if [ -n "${PARTS:-}" ]; then touch "$LAB/.parts_stop"; wait "$PARTS" 2>/dev/null || true; PARTS=""; fi
if [ -n "${SYNC:-}" ]; then touch "$COORD/.stop"; wait "$SYNC" 2>/dev/null || true; SYNC=""; fi
rm -f "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || true
if [ -d "$SEND" ] && [ -n "$(ls "$SEND" 2>/dev/null)" ]; then
  cp "$LOG" "$SEND/" 2>/dev/null || true
  echo "  this machine's zips (no ROM / saves / savestates inside): $SEND"
  ls -l "$SEND" | awk 'NR > 1 {printf "    %-64s %6.1f MB\n", $9, $5 / 1048576}'
  if [ "${HM64_FILE_BG:-1}" = 1 ]; then
    BG="$HM64_DIR/pool/bg/casts-winter-baby-liehigh-nohorse-4f3b-t180-$STAMP"; mkdir -p "$BG/camp"
    ( cd "$HERE" && tar cf - . ) | ( cd "$BG/camp" && tar xf - ) || die "could not copy $HERE to $BG/camp"
    nohup bash "$BG/camp/tools/hm64_after.sh" "$BG" "$LAB" "$HM64_DIR" any "$NAMES" > "$BG/after.log" 2>&1 < /dev/null &
    echo "  upload to lab-data going on in the background (pid $!, log $BG/after.log; the pulse shows it)"
  elif [ "${HM64_MARRIED_NO_UPLOAD:-0}" != 1 ] && [ -f "$HM64_DIR/tools/hm64_labdata.sh" ]; then
    bash "$HM64_DIR/tools/hm64_labdata.sh" </dev/null || echo "  warning: the results were NOT uploaded to the lab-data branch (see above)"
  fi
fi
RC=0
if [ "$YIELD" = 1 ]; then RC=7; elif [ "$BLOCKED" = 1 ]; then RC=6; elif [ "$SKID" = 1 ]; then RC=5; fi
echo
echo "------------------------------------------------------------------------------------------------"
case "$RC" in 0) RW='done (every bag of it is done or running here)' ;; 5) RW='skid empty (the rest is held by other machines)' ;; 6) RW='waiting on another machine (a foundation is not ready here yet)' ;; *) RW='left for work of a higher priority' ;; esac
NR=""; [ "$WORKED" = 1 ] || NR=', nothing run here'
echo " GAME FILE winter-baby-liehigh-nohorse-4f3b, job $JOB on $MACHINE: $RW   ($(( ($(date +%s) - T_ALL) / 60 )) min$NR)"
echo "------------------------------------------------------------------------------------------------"
exit "$RC"
