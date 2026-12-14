#!/usr/bin/env python3
"""The dog-watch's phase 3 shared by every machine (2026-12-06, job board; Thomas: "remove the special-ness of my m4 ...
each job type is split and shared").

Phase 3 of a dog-watch run (tools/zigzag_campaign.py, stages Z7 + Z8) casts every game frame 0.1-40 s on the heaviest
dog lines and checks some members of each line from their own route. Its job lists follow from the phase-1 files alone
(zz_lines.json, Z6_lines.jsonl): this tool builds the SAME lists as zigzag_campaign.main() does on a fresh run (same
order, the same random.Random(7) draws for the 1% verify casts and the member checks) and runs them as shared lists,
cut in parts and claimed through tools/coord.py like the cast lists (tools/fullday_campaign.run_stage_shared, rolling
worker, job board: no direction, skid empty = exit 5). Each machine writes the rows of the parts it ran to its own
<out>/Z7_casts.jsonl / Z8_members.jsonl; "assemble" merges every machine's rows (a job two machines ran must give the
same row) and writes the dog-watch report, so the result is the folder a one-machine run would have made.

  python3 tools/dw_shared.py lists    --preset dogwatch --p1 P1DIR [--label L]
  python3 tools/dw_shared.py casts    --preset dogwatch --p1 P1DIR --out RESDIR --label L [--workers N]
  python3 tools/dw_shared.py assemble --preset dogwatch --p1 P1DIR --out RESDIR --label L PARTDIR ...
  python3 tools/dw_shared.py markdone --preset dogwatch --p1 P1DIR --label L
      (a dog-watch whose phase 3 is already complete - e.g. made by one machine before the job board: its four lists
       are written as done, so no machine casts them again)
  python3 tools/dw_shared.py reopen   --preset dogwatch --p1 P1DIR --out RESDIR --label L PARTDIR ...
      (2026-12-06c, the end of the dog-watch: the assembly found rows missing. Parts marked done by a machine that left
       the pool - silent on lab-coord for HM64_JB_LOST_MIN min - are reopened, coord.reopen; exit 0 nothing missing,
       4 parts reopened, 5 waiting for a live machine's upload or a part still being cast)

The four lists are named <label>.dw.Z7p0, <label>.dw.Z8p0, <label>.dw.Z7p1, <label>.dw.Z8p1 (HM64_COORD_DIR).
2026-12-06d SNOW WAVE 1 (Thomas 17:50: "skip phase 3 for now so we can get the pages published. lets call that wave 1"):
HM64_DW_SKIP_Z7=1 leaves the Z7 casts out (they are the pool's d90 block 0 cast for cast: the same lines and frames,
checked on three sunny winter files); only the Z8 member checks run. The lists are built as always (the same random
draws), the Z7 ones are just not run; the assembly keeps any Z7 rows it finds and needs none.
Exit codes: casts 0 = every list done (by some machine), 5 = skid empty (every part left is held by another machine),
4 = job errors. assemble 0 = merged + report written, 2 = rows still missing, 3 = two machines' rows differ.
"""
from __future__ import annotations

import argparse
import json
import os
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))
sys.path.insert(0, str(HERE.parent / "experiments"))

DW_CODE = "dw-shared-3 (2026-12-06: the dog-watch's phase 3 (Z7 casts, Z8 member checks) as shared lists + assembly; 12-06c: reopen, empty lists done; 12-06d: HM64_DW_SKIP_Z7; 12-06e: the command line on Python 3.11 / 3.12)"
SKIP = {"_job", "_t", "_wall", "_worker", "_tries", "wall"}         # timing fields (as pool_merge.py, but "t" is kept)


def load_jsonl(p):
    out = []
    p = Path(p)
    if p.exists():
        with p.open() as f:
            for ln in f:
                try:
                    out.append(json.loads(ln))
                except ValueError:
                    pass
    return out


def ok_rows(p):
    return [r for r in load_jsonl(p) if "_error" not in r and "error" not in r]


def build_lists(p1, cfg, cast_max_lines=0):
    """[(kind, phase, jobs)] in running order: Z7 p0, Z8 p0, Z7 p1, Z8 p1 - zigzag_campaign.main() on a fresh run
    (no Z7 rows yet: done_hash empty), from the phase-1 files in p1."""
    p1 = Path(p1)
    lines = json.load(open(p1 / "zz_lines.json"))
    nat = {r["key"]: r for r in ok_rows(p1 / "Z6_lines.jsonl") if r.get("ok")}
    order = sorted((k for k in lines if k in nat), key=lambda k: -lines[k]["w"])
    tot = sum(lines[k]["w"] for k in order) or 1.0
    cover, acc, cut = cfg.get("cast_cover", 1.0), 0.0, len(order)
    for i, k in enumerate(order):
        acc += lines[k]["w"] / tot
        if acc >= cover - 1e-9:
            cut = i + 1
            break
    order = order[:cut]
    if cast_max_lines:
        order = order[:cast_max_lines]
    rnd = random.Random(7)
    bite_cfg = {}
    if cfg.get("bites_max", 2) > 2 or os.environ.get("HM64_ZZ_BITE_UNTIL"):
        bu = int(float(os.environ["HM64_ZZ_BITE_UNTIL"]) * 60) - 2 if os.environ.get("HM64_ZZ_BITE_UNTIL") else cfg["bite_until"]
        bite_cfg = {"bites_max": max(3, cfg.get("bites_max", 16)), "bite_until": bu}
    out = []
    for phase, (lo, hi) in enumerate(((cfg["cast_lo"], cfg["cast_split"]), (cfg["cast_split"] + 1, cfg["cast_hi"]))):
        jobs, seen = [], set()
        verify = []
        for key in order:
            hs = dict(nat[key]["hashes"])
            want = [(k, hs[k]) for k in range(lo + (lo % 2), hi + 1, cfg["cast_step"]) if k in hs]
            todo = []
            for k, h in want:
                if h in seen:
                    if rnd.random() < cfg["verify"]:
                        verify.append((key, k, h))
                    continue
                seen.add(h)
                todo.append((k, h))
            rep = lines[key]["rep"]
            for i in range(0, len(todo), 24):
                chunk = todo[i:i + 24]
                jobs.append({"key": key, "b": rep["b"], "D": rep["D"], "B": rep["B"], "casts": chunk,
                             "tag": f"p{phase}:{key}:{chunk[0][0]}", **bite_cfg})
        for key, k, h in verify:
            rep = lines[key]["rep"]
            jobs.append({"key": key, "b": rep["b"], "D": rep["D"], "B": rep["B"], "casts": [(k, h)],
                         "tag": f"v{phase}:{key}:{k}"})
        out.append(("Z7", phase, jobs))
        vj = []
        for key in order:
            ms = [m for m in lines[key]["members"] if "k_off" in m and (m["k_off"] > 0 or m is not lines[key]["rep"])]
            ms = [m for m in ms if (m["b"], m["D"], m["B"]) != (lines[key]["rep"]["b"], lines[key]["rep"]["D"],
                                                               lines[key]["rep"]["B"])]
            if not ms:
                continue
            pick = [m for m in ms if rnd.random() < max(cfg["verify"] * 2, 0.02)] or ([ms[0]] if len(vj) < 8 else [])
            if cfg.get("member_cap_line") and len(pick) > cfg["member_cap_line"]:
                pick = rnd.sample(pick, cfg["member_cap_line"])
            grid = list(range(lo + (lo % 2), hi + 1, cfg["cast_step"]))
            for m in pick:
                ko = m.get("k_off", 0)
                taus = sorted({k - ko for k in rnd.sample(grid, min(3, len(grid))) if k - ko >= cfg["cast_lo"]})
                if taus:
                    vj.append({"line": key, "b": m["b"], "D": m["D"], "B": m["B"], "taus": taus,
                               "k_off": m.get("k_off", 0), "tag": f"m{phase}:{key}:{m['b']}:{m['D']}:{m['B']}"})
        if cfg.get("member_cap") and len(vj) > cfg["member_cap"]:
            vj = rnd.sample(vj, cfg["member_cap"])
        out.append(("Z8", phase, vj))
    return out


FILE = {"Z7": "Z7_casts.jsonl", "Z8": "Z8_members.jsonl"}


def preset(name):
    import zigzag_campaign as ZC                    # the lab's own presets (tools/ is on sys.path)
    if name not in ZC.PRESETS:
        sys.exit(f"STOP: preset {name} is not in tools/zigzag_campaign.py")
    return dict(ZC.PRESETS[name])


def cmd_lists(a):
    cfg = preset(a.preset)
    for kind, ph, jobs in build_lists(a.p1, cfg, a.cast_max_lines):
        print(f"{a.label}.dw.{kind}p{ph}: {len(jobs)} jobs" + (f" (first {jobs[0]['tag']}, last {jobs[-1]['tag']})" if jobs else ""))
    return 0


def skip_z7():
    return os.environ.get("HM64_DW_SKIP_Z7", "0") == "1"


def cmd_casts(a):
    cfg = preset(a.preset)
    lists = build_lists(a.p1, cfg, a.cast_max_lines)
    from tools.common import default_rom, default_sram
    import zigzag_jobs as ZJ
    from fullday_campaign import run_stage_shared
    if not os.environ.get("HM64_COORD_DIR"):
        sys.exit("STOP: HM64_COORD_DIR is not set: dw_shared.py casts is the shared phase 3 (the runner sets it)")
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    rom, sram = default_rom(), default_sram()
    print(f"{DW_CODE}  {a.label}: phase 3 as {len(lists)} shared lists ({', '.join(f'{k}p{p} {len(j)}' for k, p, j in lists)} jobs)", flush=True)
    rc = 0
    for kind, ph, jobs in lists:
        if kind == "Z7" and skip_z7():                # 2026-12-06d snow wave 1: no Z7 casts (not opened, not marked)
            continue
        if not jobs:                                  # 2026-12-06c: an empty list is written as done (else it never is)
            from coord import Coord, list_status
            name = f"{a.label}.dw.{kind}p{ph}"
            C = Coord(os.environ["HM64_COORD_DIR"], name, os.environ.get("HM64_COORD_MACHINE", ""), "any", 1)
            C.set_jobs([])
            st = list_status(os.environ["HM64_COORD_DIR"], name)
            if st["done"] < st["blocks"]:
                C.mark_done(0, old=True)
            continue
        fn = ZJ.zz_cast_job if kind == "Z7" else ZJ.zz_member_cast_job
        r = run_stage_shared(f"{kind} {'0-20 s' if ph == 0 else '20-40 s'}", fn, jobs, out / FILE[kind], a.workers, rom, sram,
                             lambda j: j["tag"], list_name=f"{a.label}.dw.{kind}p{ph}")
        if r == 4:
            print(f"[dw] {kind} p{ph}: job errors - stopping (the same command runs them again)", flush=True)
            return 4
        if r == 5:
            rc = 5
    print("[dw] " + ("every part of phase 3 is done or running here" if rc == 0 else
                     "the parts of phase 3 left are all held by other machines: skid empty"), flush=True)
    return rc


def cmd_markdone(a):
    cfg = preset(a.preset)
    from coord import Coord, list_status
    root = os.environ.get("HM64_COORD_DIR")
    me = os.environ.get("HM64_COORD_MACHINE", "")
    if not root or not me:
        sys.exit("STOP: HM64_COORD_DIR and HM64_COORD_MACHINE are needed")
    for kind, ph, jobs in build_lists(a.p1, cfg, a.cast_max_lines):
        if kind == "Z7" and skip_z7():
            continue
        name = f"{a.label}.dw.{kind}p{ph}"
        C = Coord(root, name, me, "any", int(os.environ.get("HM64_COORD_BLOCKS", "50") or 50))
        blocks = C.set_jobs([j["tag"] for j in jobs])
        st = list_status(root, name)
        mine = C._parse(C.mine)["b"]
        n = 0
        for b in range(len(blocks)):
            if mine.get(b, ("", 0))[0] != "done":
                C.mark_done(b, old=True)
                n += 1
        print(f"[dw] {name}: {len(jobs)} jobs in {len(blocks)} parts - marked done ({n} new marks; was {st['done']} done)", flush=True)
    return 0


def body(r):
    return json.dumps({k: v for k, v in r.items() if k not in SKIP}, sort_keys=True)


def cmd_assemble(a):
    cfg = preset(a.preset)
    lists = build_lists(a.p1, cfg, a.cast_max_lines)
    out = Path(a.out)
    want = {"Z7": [], "Z8": []}
    for kind, ph, jobs in lists:
        if kind == "Z7" and skip_z7():
            continue
        want[kind] += [j["tag"] for j in jobs]
    srcs = [out] + [Path(p) for p in a.parts]
    merged, clash, missing = {}, [], {}
    for kind in ("Z7", "Z8"):
        seen = {}
        for d in srcs:
            for r in ok_rows(d / FILE[kind]):
                tag = (r.get("_job") or {}).get("tag") or r.get("tag")
                if tag is None or r.get("ok", True) is False:
                    continue
                if tag in seen:
                    if body(seen[tag]) != body(r):
                        clash.append((kind, tag, str(d)))
                else:
                    seen[tag] = r
        tags = set(want[kind])
        missing[kind] = [t for t in want[kind] if t not in seen]
        extra = len([t for t in seen if t not in tags])
        merged[kind] = [seen[t] for t in want[kind] if t in seen]
        if kind == "Z7" and skip_z7():                # wave 1: keep whatever Z7 rows there are (none needed)
            merged[kind], extra = [seen[t] for t in sorted(seen)], 0
        print(f"[assemble] {kind}: {len(want[kind])} jobs in the lists, {len(merged[kind])} have a row, "
              f"{len(missing[kind])} missing" + (f", {extra} rows of other jobs left out" if extra else ""), flush=True)
    if clash:
        print(f"STOP: {len(clash)} jobs came out DIFFERENT on two machines (first: {clash[:3]}). Nothing written.", flush=True)
        return 3
    if any(missing.values()):
        print(f"[assemble] not complete yet (first missing: {[m[:2] for m in missing.values() if m][0]})", flush=True)
        return 2
    for kind in ("Z7", "Z8"):
        p = out / FILE[kind]
        if p.exists() and not (out / (FILE[kind] + ".local")).exists():
            p.rename(out / (FILE[kind] + ".local"))           # this machine's own part, kept as it was
        tmp = out / (FILE[kind] + ".tmp")
        with tmp.open("w") as f:
            for r in merged[kind]:
                f.write(json.dumps(r) + "\n")
        tmp.replace(p)
    try:
        from tools import zigzag_report
        zigzag_report.write(out, cfg, a.preset)
    except Exception as e:                                   # as zigzag_campaign.report: never kill the run
        import traceback
        print(f"report failed: {e}\n{traceback.format_exc()[-600:]}", flush=True)
    print(f"[assemble] {a.label}: phase 3 assembled from {len(srcs)} sources ({len(merged['Z7'])} Z7 + {len(merged['Z8'])} Z8 rows)", flush=True)
    return 0


def cmd_reopen(a):
    """2026-12-06c: the assembly found rows missing - reopen the parts of machines that left the pool (coord.reopen)."""
    cfg = preset(a.preset)
    from coord import Coord, reopen
    root, me = os.environ.get("HM64_COORD_DIR"), os.environ.get("HM64_COORD_MACHINE", "")
    if not root or not me:
        sys.exit("STOP: HM64_COORD_DIR and HM64_COORD_MACHINE are needed")
    have = {"Z7": set(), "Z8": set()}
    for d in [Path(a.out)] + [Path(p) for p in a.parts]:       # the rows the assembly reads, by its own rule
        for kind in have:
            for r in ok_rows(d / FILE[kind]):
                tag = (r.get("_job") or {}).get("tag") or r.get("tag")
                if tag is not None and r.get("ok", True) is not False:
                    have[kind].add(tag)
    rc = 0
    for kind, ph, jobs in build_lists(a.p1, cfg, a.cast_max_lines):
        if not jobs or (kind == "Z7" and skip_z7()):
            continue
        name = f"{a.label}.dw.{kind}p{ph}"
        C = Coord(root, name, me, "any", int(os.environ.get("HM64_COORD_BLOCKS", "50") or 50))
        C.set_jobs([j["tag"] for j in jobs])
        r = reopen(C, have[kind])
        miss = sum(1 for j in jobs if j["tag"] not in have[kind])
        if miss or r["missing"]:
            print(f"[reopen] {name}: {len(jobs)} jobs, {miss} without a row; parts missing {len(r['missing'])}, reopened "
                  f"{r['reopened'] or 'none'}" + (f" ({'done by ' + ', '.join(r['lost']) + ': silent' if r['lost'] else 'their owners are alive, but the rows never came'})" if r["reopened"] else "")
                  + (f", waiting for {sorted({m for v in r['waiting'].values() for m in v})} ({len(r['waiting'])} parts)" if r["waiting"] else "")
                  + (f", still being cast {len(r['open'])}" if r["open"] else ""), flush=True)
        if r["reopened"]:
            rc = 4
        elif (r["waiting"] or r["open"]) and rc == 0:
            rc = 5
    return rc


class _Parser(argparse.ArgumentParser):
    """2026-12-06e: a bad command line stops loudly with exit 1. argparse's own exit 2 is the runner's "rows still
    missing" (assemble), so a command line Python 3.11 / 3.12 did not accept read as missing rows for hours."""
    def error(self, message):
        self.print_usage(sys.stderr)
        sys.exit(f"STOP: dw_shared.py: {message}")


def main():
    ap = _Parser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["lists", "casts", "assemble", "markdone", "reopen"])
    ap.add_argument("--preset", default="dogwatch")
    ap.add_argument("--p1", required=True)
    ap.add_argument("--out")
    ap.add_argument("--label", default="dw")
    ap.add_argument("--workers", type=int, default=max(1, (os.cpu_count() or 2) - 1))
    ap.add_argument("--cast-max-lines", type=int, default=int(os.environ.get("HM64_ZZ_MAX_LINES", "0") or 0))
    ap.add_argument("parts", nargs="*")
    # 2026-12-06e: intermixed - the runner calls "assemble --out A part1 part2 ..." (the command, an option, then the
    # parts); before Python 3.13 parse_args() takes the parts as unrecognized arguments (exit 2)
    a = ap.parse_intermixed_args()
    if a.cmd not in ("lists", "markdone") and not a.out:
        ap.error("--out is needed")
    return {"lists": cmd_lists, "casts": cmd_casts, "assemble": cmd_assemble, "markdone": cmd_markdone,
            "reopen": cmd_reopen}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
