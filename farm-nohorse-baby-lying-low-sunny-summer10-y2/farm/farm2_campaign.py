#!/usr/bin/env python3
"""farm2_campaign.py OUT --mode full|twin [--workers N] [--limit N] [--chains N]: one game file's farm table (2026-12-22).
  A  the lab's own boot and house stages (tools/zigzag_campaign.py --preset dogwatch --stop-after Z2)
  B  every farm arrival the house stage reached, weighted as the lab does (no cut on late arrivals: the 8-VI cut left out half
     of the mornings, 2026-12-21): numbers, dog, Power Nuts to 5 PM; each arrival by two routes where there are two
  C  full, sunny: every attempt of the day (tree_job); full, rain: --chains random days per different morning (chain_job);
     twin: one random day per different morning
Env: LAB, HM64_ROM, HM64_SRAM, HM64_ZZ_STORE. Resumable: finished jobs are kept. Exit 0 = every job done (what a gate found is in "problems"), 3 = jobs missing."""
import argparse, hashlib, json, os, subprocess, sys, time
from collections import Counter, defaultdict
from pathlib import Path
LAB = Path(os.environ["LAB"]); HERE = Path(__file__).resolve().parent; sys.path[:0] = [str(LAB), str(LAB / "experiments"), str(LAB / "tools"), str(HERE)]
import zigzag_campaign as ZC      # noqa: E402
import farm2_jobs as F2           # noqa: E402


def arrivals(dw, cfg):
    """-> weight per farm state, routes per farm state [(VIs after the fastest, house, U, V)], failed house routes"""
    hw, hvi = Counter(), {}
    for row in ZC.menu_rows(dw, cfg):
        for x in row["rows"]:
            if x.get("house"): hw[(row["T"], x["house"])] += 1.0 / row["T"]; hvi[x["house"]] = x["house_vi"]
    h0 = cfg.get("house_ref") or min(hvi.values()); hk = {h for h, v in hvi.items() if ZC.house_ok(v, h0, cfg)}
    z2 = [x for x in ZC.mine(ZC.ok_rows(dw / "Z2_house.jsonl"), cfg, Us="Us", Vs="Vs") if x["h"] in hk]
    fmin = min(r[2] for x in z2 for r in x["rows"] if r[2] is not None); h2f, reps, fails = defaultdict(Counter), defaultdict(list), 0
    for x in z2:
        for U, V, rel, key, draw in x["rows"]:
            if rel is None: fails += 1
            else: h2f[x["h"]][key] += 1; reps[key].append((rel - fmin, x["h"], U, V))
    byT = defaultdict(Counter)
    for (T, h), w in hw.items():
        if h in hk:
            for f, wf in ZC.norm(h2f.get(h, {})).items(): byT[T][f] += w * wf
    W = Counter()
    for T, d in byT.items():
        for f, w in ZC.norm(d).items(): W[f] += w / len(byT)
    return W, reps, fails


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("out"); ap.add_argument("--mode", choices=["full", "twin"], default="full"); ap.add_argument("--workers", type=int, default=2)
    ap.add_argument("--limit", type=int, default=0); ap.add_argument("--chains", type=int, default=8); a = ap.parse_args()
    out = Path(a.out).resolve(); out.mkdir(parents=True, exist_ok=True); claims = out / "claims"; claims.mkdir(exist_ok=True); [p.unlink() for p in claims.glob("*/*") if not p.stat().st_size]      # a claim cut before its name was in it belongs to nobody
    rom, sram = os.environ["HM64_ROM"], os.environ["HM64_SRAM"]
    cfg = dict(ZC.PRESETS["dogwatch"]); t0 = time.time(); T = lambda: f"{time.time() - t0:.0f} s"
    r = subprocess.run([sys.executable, str(LAB / "tools" / "zigzag_campaign.py"), "--preset", "dogwatch", "--workers", str(a.workers), "--out", str(out / "dw"), "--stop-after", "Z2"], cwd=str(LAB))
    if r.returncode: print("STOP: the boot / house stages ended with", r.returncode, flush=True); return 2
    W, reps, fails = arrivals(out / "dw", cfg); fs = sorted(W, key=lambda f: (-W[f], f)); tA = time.time() - t0
    print(f"[farm2] {len(fs)} farm arrivals (weights {sum(W.values()):.4f}), latest {max(min(v)[0] for v in reps.values())} VIs after the fastest; house routes that failed: {fails}; {T()}", flush=True)
    if a.limit: fs = fs[:a.limit]
    jobs = []
    for f in fs:
        rr = sorted(reps[f]); pick = [list(rr[0][1:])]
        two = next((x for x in rr[1:] if x[1] != rr[0][1]), rr[-1] if len(rr) > 1 else None)
        if two: pick.append(list(two[1:]))
        jobs.append({"f": f, "reps": pick, "late": rr[0][0], "claims": str(claims)})
    pB = out / "F1_mornings.jsonl"; ZC.run_stage("mornings", F2.morning_job, jobs, pB, a.workers, False, rom, sram, key=lambda j: j["f"])
    M = {x["f"]: x for x in ZC.ok_rows(pB)}; errs = [x for x in ZC.load_jsonl(pB) if "_error" in x and x["_job"]["f"] not in M]; tB = time.time() - t0
    first = {x["key"]: x for x in M.values() if x["first"]}; wt = Counter()
    for f in fs:
        if f in M: wt[M[f]["key"]] += W[f]
    bad = Counter()
    for x in M.values():
        if x["stop"] != 237: bad["Jack stops elsewhere"] += 1
        if "second" in x and x["second"] != [x["stop"], x["key"]]: bad["two routes to one arrival differ"] += 1
        if x["key"] not in first: bad["its first morning is missing"] += 1
    for x in first.values():
        if x["hour17"] != F2.HOUR17 or not x["pause"]: bad["another clock"] += 1
        if x["tool"] != 2 or x["nut_bits"] & 1: bad["no hoe, or the Nut already taken"] += 1
        if x["tok"] is None: bad["a sparrow stays all day"] += 1
        if any(b[1] != 11 for b in x["birds"]): bad["an animal that is not a sparrow"] += 1
    wan = next(iter(first.values()))["world"]["wan"] if first else None; rain = bool(first) and next(iter(first.values()))["weather"] == 2
    worlds = Counter(hashlib.sha256(json.dumps(x["world"], sort_keys=True).encode()).hexdigest()[:12] for x in first.values())
    print(f"[farm2] {len(first)} different mornings, {sum(len(x['nuts']) for x in first.values())} Power Nuts on them; problems: {dict(bad) or 'none'}; job errors {len(errs)}; worlds {dict(worlds)}; {T()}", flush=True)
    order = sorted((x for x in first.values() if x["tok"] is not None), key=lambda x: -wt[x["key"]]); res = {}
    if a.mode == "full" and not rain:
        J = [{"id": f"{x['f']}:{K}", "rep": x["reps"][0], "f": x["f"], "tok": x["tok"], "wan": wan, "K": K, "claims": str(claims)} for x in order for K in x["nuts"] if K >= x["tok"] + 50]
        J.sort(key=lambda j: j["K"]); pC = out / "F2_tree.jsonl"; ZC.run_stage("every attempt", F2.tree_job, J, pC, a.workers, False, rom, sram, key=lambda j: j["id"])
        R = ZC.ok_rows(pC); wins = [w for x in R for w in x["wins"]]
        res = {"top windows": len(J), "done": len({x["id"] for x in R}), "lines": sum(len(x["lines"]) for x in R), "windows": len(wins), "Nut came": sum(w[3] for w in wins), "deepest": max([w[0] for w in wins] or [0]),
               "new lines per window": dict(sorted(Counter(len(w[4]) for w in wins).items())), "lines by misses": dict(sorted(Counter(len(l["path"]) for x in R for l in x["lines"]).items()))}
        if res["done"] != len(J): bad["attempt jobs missing"] += len(J) - res["done"]
        if res["Nut came"] != res["windows"]: bad["a Power Nut that did not come"] += res["windows"] - res["Nut came"]
    else:
        n = a.chains if a.mode == "full" else 1
        J = [{"id": f"{x['f']}#{c}", "rep": x["reps"][0], "f": x["f"], "tok": x["tok"], "wan": wan, "seed": int(x["f"][:8], 16) * 100 + c} for x in order for c in range(n)]
        pC = out / "F2_chains.jsonl"; ZC.run_stage("random days", F2.chain_job, J, pC, a.workers, False, rom, sram, key=lambda j: j["id"]); R = ZC.ok_rows(pC); rel = [q for x in R for q in x["rels"]]
        res = {"days": len(J), "done": len({x["id"] for x in R}), "releases": len(rel), "Nuts": sum(q[3] for q in rel), "on the frame": sum(q[1] == 0 for q in rel), "Nut on the frame": sum(q[1] == 0 and q[3] for q in rel), "most misses in one day": max([sum(not q[3] for q in x["rels"]) for x in R] or [0])}
        if res["done"] != len(J): bad["random days missing"] += len(J) - res["done"]
        if res["Nut on the frame"] != res["on the frame"]: bad["a Power Nut that did not come"] += res["on the frame"] - res["Nut on the frame"]
    S = {"code": F2.CODE, "mode": a.mode, "save": Path(sram).name, "save_sha256": hashlib.sha256(Path(sram).read_bytes()).hexdigest(), "rain": rain, "arrivals": len(fs), "arrivals done": len(M), "different mornings": len(first),
         "weight done": sum(W[f] for f in M), "Power Nuts per morning": dict(sorted(Counter(len(x["nuts"]) for x in first.values()).items())), "worlds": dict(worlds), "problems": dict(bad), "job errors": len(errs), "result": res,
         "seconds": [round(tA), round(tB - tA), round(time.time() - t0 - tB)], "workers": a.workers, "limit": a.limit}
    (out / "farm2_weights.json").write_text(json.dumps({"W": {f: W[f] for f in W}, "late": {f: min(reps[f])[0] for f in reps}, "key": {f: M[f]["key"] for f in M}}, separators=(",", ":")))
    (out / "farm2_summary.json").write_text(json.dumps(S, indent=1)); print(json.dumps(S, indent=1), flush=True)
    for e in errs[:3]: print("job error:", e["_error"][-500:], flush=True)
    whole = not errs and len(M) == len(fs) and not any("missing" in b for b in bad)
    print("FARM2", "COMPLETE" if whole and not bad else "COMPLETE, WITH NOTES (see problems)" if whole else "NOT COMPLETE", T(), flush=True); return 0 if whole else 3


if __name__ == "__main__": sys.exit(main())
