"""Merge the result parts several Macs made of ONE job list (2026-11-25).

  python3 -I pool_merge.py --out MERGED.jsonl PART.jsonl[.gz] [PART ...] [--key tag] [--expect N]

Rows are keyed by their job tag (row["_job"][key]); error rows and refused rows (ok false) are dropped. A job several
Macs ran must give the same row (timing fields aside): a difference is reported and stops the merge with exit 3,
because the lab is deterministic and two Macs must agree. The output is ordered by first appearance.
2026-12-07c (simulated casts): a cast row with "sim": 1 came from the beach simulator (kit fullday-2-sim); its bites'
third field is the simulator's state key, not the emulator's cast_hash. Two rows of one job agree when every cast agrees:
casts of the same kind (both simulated, or both emulated) on every field; a simulated and an emulated cast on every field
the two kinds share (ok, e, d, p, g, t, and each bite's label and catch). The "sim", "simv", "sim_why" fields and the job's
"_sim" / "_sim_diff" notes are not compared."""
import argparse, gzip, json, sys
ap = argparse.ArgumentParser()
ap.add_argument("parts", nargs="+"); ap.add_argument("--out", required=True)
ap.add_argument("--key", default="tag"); ap.add_argument("--expect", type=int, default=0)
a = ap.parse_args()
SKIP = {"_job", "_t", "_wall", "_worker", "_tries", "t", "wall", "_sim", "_sim_diff"}
SIMF = {"sim", "simv", "sim_why"}
def rows(p):
    f = gzip.open(p, "rt") if p.endswith(".gz") else open(p)
    with f:
        for ln in f:
            try:
                yield json.loads(ln)
            except ValueError:
                continue                                  # a line still being written when the part was copied
def body(r):
    return json.dumps({k: v for k, v in r.items() if k not in SKIP}, sort_keys=True)
def _cast(c, shared):
    x = {k: v for k, v in c.items() if k not in SIMF}
    if shared:
        x["b"] = [[b[0], b[1]] for b in x.get("b", [])]
    return json.dumps(x, sort_keys=True)
def same(a, b):
    if body(a) == body(b):
        return True
    ra = {k: v for k, v in a.items() if k not in SKIP and k != "casts"}
    rb = {k: v for k, v in b.items() if k not in SKIP and k != "casts"}
    ca, cb = a.get("casts"), b.get("casts")
    if json.dumps(ra, sort_keys=True) != json.dumps(rb, sort_keys=True) or not isinstance(ca, list) or not isinstance(cb, list) or len(ca) != len(cb):
        return False
    for x, y in zip(ca, cb):
        shared = (x.get("sim") == 1) != (y.get("sim") == 1)
        if _cast(x, shared) != _cast(y, shared):
            return False
    return True
seen, order, stats, clash = {}, [], [], []
for p in a.parts:
    n = new = dup = bad = 0
    for r in rows(p):
        n += 1
        if "_error" in r or "error" in r or r.get("ok", True) is False or a.key not in r.get("_job", {}):
            bad += 1; continue
        k = r["_job"][a.key]
        if k in seen:
            dup += 1
            if not same(seen[k], r): clash.append((k, p))
        else:
            seen[k] = r; order.append(k); new += 1
    stats.append((p, n, new, dup, bad))
for p, n, new, dup, bad in stats:
    print(f"  {p}: {n} rows, {new} new, {dup} also made by another part, {bad} error / refused rows left out")
print(f"merged: {len(order)} jobs" + (f" of {a.expect} expected" if a.expect else ""))
if clash:
    print(f"STOP: {len(clash)} jobs came out DIFFERENT on two Macs (first: {clash[:3]}). Nothing written.")
    sys.exit(3)
with open(a.out, "w") as f:
    for k in order: f.write(json.dumps(seen[k], separators=(",", ":")) + "\n")
if a.expect and len(order) != a.expect:
    print(f"NOT COMPLETE: {a.expect - len(order)} jobs missing"); sys.exit(2)
