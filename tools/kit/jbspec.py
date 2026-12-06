"""The job board of a game-file campaign (2026-12-06; used by newfile.py and by the campaign builders): the names of
every bag and shared list the runner (run_hm64_file.sh, kit 2026-12-06a) and the pool's board (hm64_pool.sh) use.

  dogwatch  [labels]                                        -> bags <L>.dw1, lists <L>.dw.Z7p0 ..., bag <L>.dwasm
  casts     [<L>.<tag>-<slot>-<window>.FD_casts_bNN, ...]   (HM64_COORD_CAMPAIGN=<L>, folder results/fullday/<tag>-<slot>-<window>)
  nutplan   [casts-<name>.nutplan]
"""


def windows_of(slot, windows, windows_sunny):
    return windows_sunny if slot == "sunny" and windows_sunny else windows


def blocks_of(spec):
    out = []
    for w in spec.split():
        p = w.split(":")
        lo, hi = p[3].split("-") if "-" in p[3] else (p[3], p[3])
        out.append((p[0], list(range(int(lo), int(hi) + 1))))
    return out


def board(name, tag, labels, slots, windows, windows_sunny, skip_z7=False):
    """labels: {slot: label}; slots: the saves this campaign casts, in the runner's order (ONLY).
    skip_z7 (2026-12-06d, snow wave 1): the dog-watch's phase 3 = its Z8 lists only (board.dw_lists)."""
    casts = []
    for s in slots:
        for wn, bl in blocks_of(windows_of(s, windows, windows_sunny)):
            casts += [f"{labels[s]}.{tag}-{s}-{wn}.FD_casts_b{b:02d}" for b in bl]
    b = {"dogwatch": [labels[s] for s in slots], "casts": casts, "nutplan": [f"casts-{name}.nutplan"]}
    if skip_z7:
        b["dw_lists"] = ["Z8p0", "Z8p1"]
    return {"jobs": ["dogwatch", "casts", "nutplan"], "board": b}


def labdata_lines(name, labels, slots):
    """the lab-data map lines of the job board's own zips (each machine's phase-3 rows)"""
    return [f"{name}-{s}|hm64-dwcasts-{labels[s]}@*.zip|0|each" for s in slots]
