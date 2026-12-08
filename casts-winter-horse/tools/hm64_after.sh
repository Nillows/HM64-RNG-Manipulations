#!/bin/bash
# HM64 lab pool (2026-12-01): what comes after a campaign run on this machine, in the background, so its next campaign
# can start at once:
#   1. the upload of this machine's results to the lab-data branch (tools/hm64_labdata.sh: one upload at a time per
#      machine; while a new lab run goes it uploads only files that have not changed for 120 s, so it first waits a
#      little longer than that after the run that made them)
#   2. on the main Mac of a casts campaign: next/plan/auto_plan.py (waits for every machine's casts on lab-data, makes
#      the Nut-check campaign zones-NAME and queues it)
#
#   bash hm64_after.sh BGDIR LAB HM64_DIR ORDER "NAMES"
#
# BGDIR = ~/Documents/hm64/pool/bg/<campaign>-<stamp>, made by the runner: camp/ = its own copy of the campaign folder
# (the run folder can be replaced by the next run of the same campaign), status = what this script is doing. Written
# so it can run again after a cut (reboot, closed session): the upload and the plan both skip what is already done.
# The work loop of the pool script starts it again when its status is not "done" and its process is gone.
set -u
BG=$1; LAB=$2; HM=$3; ORDER=$4; NAMES=$5
C="$BG/camp"
ST="$BG/status"
now() { date '+%m-%d %H:%M'; }
echo "running $(now) pid $$" > "$ST"
echo "$$" > "$BG/pid"
printf '%s\n' "$LAB" "$HM" "$ORDER" "$NAMES" > "$BG/args"
if command -v caffeinate >/dev/null 2>&1; then caffeinate -i -w $$ & fi
[ -d "$C" ] || { echo "FAILED $(now): no campaign copy in $C" > "$ST"; exit 1; }
printf '\n==> after the run of %s on this machine (%s): upload%s\n' "$(basename "$BG")" "$(now)" "$( [ "$ORDER" = up ] && [ -f "$C/next/plan/auto_plan.py" ] && echo ' + Nut-check plan')"
S=${HM64_AFTER_SETTLE_S:-130}
echo "  waiting $S s so the run's last files count as finished for the lab-data script"
sleep "$S"
UP=skipped; PLAN=none
if [ "${HM64_MARRIED_NO_UPLOAD:-0}" != 1 ] && [ -f "$C/tools/hm64_labdata.sh" ]; then
  T="$HM/tools"; mkdir -p "$T"
  NEW=$(grep -m1 '^LABDATA_REV=' "$C/tools/hm64_labdata.sh" 2>/dev/null | cut -d'"' -f2 || true)
  OLD=""; [ ! -f "$T/hm64_labdata.sh" ] || OLD=$(grep -m1 '^LABDATA_REV=' "$T/hm64_labdata.sh" | cut -d'"' -f2 || true)
  if [ -n "$NEW" ] && [[ "$NEW" > "$OLD" ]]; then
    if [ -f "$T/hm64_labdata.sh" ]; then B="$HM/backups/$(date +%Y%m%d-%H%M%S)_tools"; mkdir -p "$B"; cp "$T/hm64_labdata.sh" "$B/"; fi
    cp "$C/tools/hm64_labdata.sh" "$T/hm64_labdata.sh"
    echo "  lab-data script $NEW installed in $T"
  fi
  echo "uploading $(now) pid $$" > "$ST"
  # 2026-12-07b: an upload in the background waits up to 4 h for this machine's other uploads (was 60 min: on the PC
  #   every queued upload gave up overnight 2026-12-06/07 while each pass took 30-66 min)
  if HM64_LABDATA_LOCK_WAIT_MIN=${HM64_LABDATA_LOCK_WAIT_MIN:-240} bash "$T/hm64_labdata.sh" </dev/null; then UP=ok; else UP=FAILED; echo "  warning: the results were NOT uploaded to the lab-data branch (see above). Try: bash $T/hm64_labdata.sh </dev/null"; fi
fi
if [ "$ORDER" = up ] && [ "${HM64_NO_AUTOPLAN:-0}" != 1 ] && [ -f "$C/next/plan/auto_plan.py" ]; then
  echo "planning $(now) pid $$ (upload $UP)" > "$ST"
  printf '\n==> C. the pier-zone Nut check (waits for every machine'"'"'s casts on lab-data, then puts the zones campaign in the queue)\n'
  if python3 -I "$C/next/plan/auto_plan.py" --campaign "$C" --lab "$LAB" --hm64 "$HM" --names "$NAMES" </dev/null; then PLAN=ok
  else PLAN=FAILED; echo "  NOTE: the pier-zone plan was NOT made (see above). The pool script's work loop starts this again; by hand:  bash $0 $BG $LAB $HM $ORDER \"$NAMES\""; fi
fi
if [ "$UP" = FAILED ] || [ "$PLAN" = FAILED ]; then
  echo "FAILED $(now): upload $UP, plan $PLAN (log $BG/after.log)" > "$ST"; exit 1
fi
echo "done $(now): upload $UP, plan $PLAN" > "$ST"
printf '\n==> AFTER-RUN DONE (%s): upload %s, plan %s\n' "$(now)" "$UP" "$PLAN"
