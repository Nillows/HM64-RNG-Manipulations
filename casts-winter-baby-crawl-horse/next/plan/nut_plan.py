"""The pier-zone run of a game file as a NUT CHECK (wave 2 C, Thomas 2026-11-29 12:36; kit 2026-11-29).

  python3 -I nut_plan.py --label LABEL --zz zz_lines.json --fd1 FD1_lines.jsonl --fd FD_DIR [FD_DIR ...]
          --out gap_plan_LABEL.json.gz [--hold 60] [--controls 12] [--max-bite 6]

Since v32.34 the rainy pages have one table: a Power Nut counts only where it comes on the same bite at the same moment
wherever Jack stops on the end of the pier (north = the recording, middle = Jack's z 176.4, south = 194.4), and only if
it bites before the dog leaves the camera's grid. So a game file's zone run needs one thing: every RECORDED Nut cast,
cast again from the middle and from the south. This plan lists exactly those:

  A     every recorded cast with a Power Nut on bites 1..MAX_BITE (B held, the tables' rule), for each zone: the line's
        heaviest member standing in that zone casts on the same frame (the member choice, job format, labels and tags of
        sunny_plan.py's part A), held to the cast's last Nut bite on bites 1..MAX_BITE + HOLD VIs (not to the end of the
        recording: nothing after the Nut decides whether the Nut holds; the row's grid samples up to there give the
        dog's exit before the Nut, which is what tools/departure_drop.py needs). Casts are chunked as sunny_plan.py does
        (at most 24 per job, first to last within 400 VIs), and a chunk whose Nut labels spread more than SPREAD VIs is
        split by Nut label, so no cast is held much past its own Nut.
  gate  CONTROLS control casts at the representative's own spot (recorded Nut casts of different lines, each held to
        its Nut + HOLD): every machine must reproduce the recorded bites up to there before its part-A rows count. No
        gate line jobs (the no-cast dog from each zone to 170 s): the one-table pages read nothing from them.

Every recorded cast row is taken from the window that recorded it longest (as zone_plan.py does); rows recorded by
several machines must agree. A line that never stands in a zone gets no casts there (counted, as sunny_plan.py counts it).
The plan file is a gap plan ("code" nut-plan-1) that run_hm64_zones.sh / gap_campaign.py run unchanged (parts: A).
"""
import argparse, collections, glob, gzip, json, os, sys

ap = argparse.ArgumentParser()
ap.add_argument("--label", required=True); ap.add_argument("--zz", required=True); ap.add_argument("--fd1", required=True)
ap.add_argument("--fd", nargs="+", required=True); ap.add_argument("--out", required=True)
ap.add_argument("--hold", type=int, default=60, help="VIs held past the cast's last Nut bite (default 60 = 1 s)")
ap.add_argument("--controls", type=int, default=12, help="control casts at the recorded spot, every machine (default 12)")
ap.add_argument("--max-bite", type=int, default=6, help="the Nut bites that count (default 6: the tables' bites 1-6)")
ap.add_argument("--spread", type=int, default=1200, help="most VIs between the Nut labels of one job (default 1200 = 20 s)")
A = ap.parse_args()

ZONES = {"middle": 176.4, "south": 194.4}                      # sunny_plan.py / zone_plan.py
END, CHUNK, SPAN = 10198, 24, 400
zone_of = lambda z: "north" if z < 161 else "middle" if z < 191 else "south"
zz = json.load(open(A.zz))
dog_at = None
rec_p = os.path.join(os.path.dirname(os.path.abspath(A.zz)), "Z0_record.json")
if os.path.isfile(rec_p):
    rec = json.load(open(rec_p)); d = (rec["record"] if "record" in rec else rec)["info"]["stages"]["5"]["dog"]; dog_at = [d["x"], d["z"]]
if dog_at is None:
    sys.exit(f"STOP: {rec_p} is missing (the dog's spot comes from the dog-watch's Z0_record.json, as zone_plan.py takes it)")

fd1 = {}
for ln in open(A.fd1):
    r = json.loads(ln)
    if r.get("ok"):
        fd1[r["key"]] = r

# every recorded cast: the longest window's row; rows of the same window from several machines must agree
rows, seen = {}, {}
nfiles = 0
for fdir in A.fd:
    lim = os.path.join(fdir, ".limits")
    if not os.path.isfile(lim):
        sys.exit(f"STOP: {fdir} has no .limits (not a full-day result folder)")
    until = int(float(open(lim).read().split()[0]) * 60) - 2
    for fn in sorted(glob.glob(os.path.join(fdir, "FD_casts_b*.jsonl"))):
        nfiles += 1
        for ln in open(fn):
            row = json.loads(ln)
            for c in row.get("casts", []):
                if "b" not in c or c.get("ok") is False:
                    continue
                kk = (row["key"], c["k"])
                # 2026-12-07c: a simulated cast ("sim": 1) keys its bites by the simulator's state, an emulated one by
                # cast_hash: the two kinds must agree on each bite's label and catch; casts of one kind on the hash too
                sig = (until, json.dumps([[b[0], b[1]] for b in c["b"]]), c.get("sim") == 1, json.dumps([b[2:] for b in c["b"]]))
                if kk in seen and seen[kk][0] == until and (seen[kk][1] != sig[1] or (seen[kk][2] == sig[2] and seen[kk][3] != sig[3])):
                    sys.exit(f"STOP: two rows of the same window disagree on {kk} ({fn}): the lab is deterministic, nothing is planned")
                if kk not in seen or until > seen[kk][0]:
                    seen[kk] = sig; rows[kk] = (until, c)
if not rows:
    sys.exit("STOP: no recorded casts in the folders given")


def nut_label(c):
    """the label of the cast's last Power Nut on bites 1..MAX_BITE, or None"""
    ns = [b[0] for b in c["b"][:A.max_bite] if b[1] == "N"]
    return ns[-1] if ns else None


def chunks(lst):                                               # lst: [k, nut, until] sorted by k
    i = 0
    while i < len(lst):
        j = i + 1
        while j < len(lst) and j - i < CHUNK and lst[j][0] - lst[i][0] <= SPAN:
            j += 1
        ch = sorted(lst[i:j], key=lambda x: x[1]); g = [ch[0]]
        for x in ch[1:]:                                       # split by Nut label: no cast held much past its Nut
            if x[1] - g[0][1] > A.spread:
                yield sorted(g); g = [x]
            else:
                g.append(x)
        yield sorted(g)
        i = j


def job(part, zn, key, m_b, D, B, rrr, casts, until, z):
    return {"key": key, "b": m_b, "D": D, "B": B, "rep_ready_rel": rrr, "casts": casts, "until": until, "tail": 0, "dog_at": dog_at,
            "spot": zn, "z": z, "part": part, "tag": f"{part}:{zn}:{key}:{B}:{until}:{casts[0][0]}"}


order = sorted((k for k in fd1 if k in zz), key=lambda k: (-zz[k]["w"], k))
jobs = {"A": [], "B1": [], "B2": [], "C": []}; gate = []; count = collections.Counter(); nomember = collections.Counter()
nuts_by_line = collections.defaultdict(list)
for (key, k), (until, c) in rows.items():
    n = nut_label(c)
    if n is not None:
        nuts_by_line[key].append([k, n, until, c])
count["recorded casts"] = len(rows)
count["recorded Nut casts (bites 1-%d)" % A.max_bite] = sum(len(v) for v in nuts_by_line.values())
missing = sorted(k for k in nuts_by_line if k not in zz or k not in fd1)
if missing:
    sys.exit(f"STOP: {len(missing)} dog lines with Nut casts are not in zz_lines.json / FD1_lines.jsonl: {missing[:4]}")
held = 0
for key in order:
    L = zz[key]; nl = sorted(nuts_by_line.get(key, []))
    if not nl:
        continue
    for zn, want in ZONES.items():
        mem = [m for m in L["members"] if "spot" in m and "k_off" in m and zone_of(m["spot"][1]) == zn]
        if not mem:
            nomember[zn] += 1; count[f"Nut casts of lines that never stand in the {zn} zone (not planned)"] += len(nl)
            continue
        near = [m for m in mem if abs(m["spot"][1] - want) <= 1.5] or mem
        m = max(near, key=lambda m: (m["w"], -m["B"], m["b"]))
        rrr = m["ready_rel"] - m["k_off"]
        for ch in chunks([[x[0], x[1], x[2]] for x in nl]):
            until = min(max(x[1] for x in ch) + A.hold, max(x[2] for x in ch))
            jobs["A"].append(job("A", zn, key, m["b"], m["D"], m["B"], rrr, [[x[0], None] for x in ch], until, round(m["spot"][1], 3)))
            count["A casts"] += len(ch); count[f"A casts {zn}"] += len(ch)
            held += sum(until - x[0] for x in ch)
# controls at the representative's spot: CONTROLS recorded Nut casts, of different lines, spread over the lines
cl_lines = [k for k in order if nuts_by_line.get(k)]
pick = [cl_lines[int(i * len(cl_lines) / A.controls)] for i in range(min(A.controls, len(cl_lines)))]
for key in pick:
    rep = zz[key]["rep"]; nl = sorted(nuts_by_line[key])
    k, n, until_rec, c = nl[len(nl) // 2]
    until = min(n + A.hold, until_rec)
    want = {str(k): [[b[0], b[1]] for b in c["b"] if b[0] <= until]}       # (label, catch): what gap_campaign.py compares
    gate.append(dict(job("gate", "rep", key, rep["b"], rep["D"], rep["B"], rep["ready_rel"], [[k, None]], until, round(rep["spot"][1], 3)), kind="cast", want=want))
    count["gate control casts"] += 1
count["gate line jobs"] = 0; count["A jobs"] = len(jobs["A"])
tags = [j["tag"] for j in jobs["A"]] + [g["tag"] for g in gate]
assert len(tags) == len(set(tags)), "duplicate tags"
plan = {"code": "nut-plan-1", "label": A.label, "dog_at": dog_at, "zones": ZONES, "end": END, "hold": A.hold, "max_bite": A.max_bite,
        "reps": {k: {a: zz[k]["rep"][a] for a in ("b", "D", "B", "ready_rel")} for k in order}, "a_lines": len({j["key"] for j in jobs["A"]}),
        "gate": gate, "jobs": jobs, "counts": dict(count), "gate_lines_fatal": False, "lines_without_member": dict(nomember),
        "held_vis_A": held, "fd_files": nfiles}
with gzip.open(A.out, "wt", compresslevel=9) as f:
    json.dump(plan, f, separators=(",", ":"))
print(A.label, "lines", len(order), "with Nut casts", len(cl_lines), "no member:", dict(nomember), "held (game s, part A):", round(held / 60))
for k, v in sorted(count.items()):
    print("  ", k, v)
