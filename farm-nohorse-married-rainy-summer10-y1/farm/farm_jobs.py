"""farm_jobs.py: the farm Power Nut dog-watch's farm stage (2026-12-21, Fable 5.2; copied from claude/tools/farm_jobs.py)."""
from __future__ import annotations
import base64, hashlib, os, random, struct, tempfile
from hm64 import addresses as A
from hm64.route import _stick
from hm64.zigzag import ZigZagInput, Session, ENT_PLAYER, ENT_DOG, sparrow_part
from zigzag_jobs import STORE, _meta, _tmpdir, _cleanup

FARM_CODE = "farmnut-1 (2026-12-21)"
NUT_BITS = 0x80215EB8
FIELD = 0x8016F500
HOLD_AFTER_STOP = 8
ZERO_AFTER_STOP = 16
SWING = 1800
TAP_LEAD, TAP = 30, "R"
ROLL_STEPS = 27
N_MAX = 9000


def _nxt(s): return (s * 1103515245 + 12345) & 0xFFFFFFFF
def roll480(s):
    s = _nxt(s); s = _nxt(s)
    return ((((s + 1) >> 16) & 0x7FFF) * 480) >> 15


class _Pad:
    def __init__(self, emu): self.emu, self.until, self.ev = emu, 0, {}
    def __call__(self, n):
        v = self.emu.vi + 1
        if v <= self.until: return _stick("DR")
        for a, name in self.ev.items():
            if a <= v < a + 2: return _stick(name)
        return 0


def _to_stop(emu, pad, rep, tmp):
    h, U, V = rep
    hp = STORE / "h" / f"{h}.st"; m = _meta(hp)
    ses = Session(emu, ZigZagInput(U=int(U), V=int(V), start_stage=1, stage_start_vi=m["stage_start"], stop_stage=2), load=hp)
    ok = ses.until_stage(2, max_vi=900); ses.close()
    if not ok: raise RuntimeError(f"route {rep} does not reach the farm")
    return to_stop_from_farm(emu, pad)


def to_stop_from_farm(emu, pad):
    F = emu.vi; pad.until = 10 ** 9; pad.ev = {}; emu.set_poll_callback(pad)
    pos = lambda: (emu.u32(ENT_PLAYER + 0x28), emu.u32(ENT_PLAYER + 0x30))
    last, moved, still, stop = pos(), None, 0, None
    while stop is None:
        emu.advance(1); p = pos()
        if emu.vi - F > 110 and p != last and moved is None: moved = emu.vi
        still = still + 1 if (moved is not None and emu.vi - moved > 20 and p == last) else 0
        if still == 6: stop = emu.vi - 6
        last = p
        if emu.vi - F > 1500: raise RuntimeError("Jack never stopped on the farm")
    pad.until = stop + HOLD_AFTER_STOP
    emu.advance(stop + ZERO_AFTER_STOP - emu.vi)
    return F, moved, stop


def _obs(emu):
    return (emu.u8(A.DOG + 0x17), emu.u8(A.DOG + 0x18), emu.u32(ENT_DOG + 0x28), emu.u32(ENT_DOG + 0x30), len(sparrow_part(emu)))


def _trace(emu, pad, Z, zstate, swings, tmp, cps=None):
    emu.load_state(zstate); assert emu.vi in (Z, Z - 1), (emu.vi, Z)
    emu.advance(Z - emu.vi); pad.until = 0; pad.ev = {Z + k: "B" for k in swings}
    S, obs, last, pause, h17, acts = {}, [], None, None, None, set()
    while emu.vi < Z + N_MAX:
        emu.advance(1); k = emu.vi - Z; S[k] = emu.u32(A.RAND_SEED); acts.add(emu.u16(A.PLAYER + 0x64))
        if h17 is None and emu.u8(A.HOUR) >= 17: h17 = k
        if emu.u16(ENT_PLAYER + 0x6A) & 0x40: pause = k; break
        if k % 2 == 0:
            o = _obs(emu)
            if o != last: obs.append((k,) + o); last = o
        if cps is not None and k % 300 == 0:
            p = os.path.join(tmp, f"c{len(cps)}.st"); v = emu.vi; emu.save_state(p); cps.append((v, p))
            if emu.vi != v: S[emu.vi - Z] = emu.u32(A.RAND_SEED)
    return S, obs, pause, h17, sorted(acts)


def farm_job(emu, j):
    reps = j["reps"]; tmp = _tmpdir(); pad = _Pad(emu); out = {"f": j["f"], "code": FARM_CODE}
    try:
        F, moved, stop = _to_stop(emu, pad, reps[0], tmp); Z = stop + ZERO_AFTER_STOP
        out.update(farm_vi=F, moved=moved - F, stop=stop - F, clock_at_stop=[emu.u8(A.HOUR), emu.u8(A.MINUTES)],
                   jack=[emu.u32(ENT_PLAYER + 0x28), emu.u32(ENT_PLAYER + 0x30)], draw_seed_at_zero=emu.u32(A.RAND_SEED),
                   nut_bits=emu.u32(NUT_BITS), tool=emu.u8(A.PLAYER + 0x1D), weather=emu.u8(A.WEATHER), season=emu.u8(A.SEASON))
        zstate = os.path.join(tmp, "z.st"); emu.save_state(zstate); Z = emu.vi if emu.vi != Z else Z
        SA, obs, pause, h17, actsA = _trace(emu, pad, Z, zstate, [], tmp)
        if pause is None: raise RuntimeError("no 5 PM pause within the trace")
        cps = []; swings = list(range(SWING, pause, SWING))
        SB, _, pauseB, _, actsB = _trace(emu, pad, Z, zstate, swings, tmp, cps)
        diff = [k for k in SA if k in SB and SA[k] != SB[k]]
        out["g0_swings_free"] = {"ok": not diff and pauseB == pause, "first_diff": diff[:1], "pause": [pause, pauseB], "idle_seen": [9 in actsA, 9 in actsB]}
        ks = sorted(SA); steps = [k for i, k in enumerate(ks) if i and SA[k] != SA[ks[i - 1]]]
        gaps = {}
        for a, b in zip(steps, steps[1:]): gaps[b - a] = gaps.get(b - a, 0) + 1
        lim = (h17 if h17 is not None else pause) - 2
        last_ok = sum(1 for i in range(len(steps) - ROLL_STEPS) if steps[i + ROLL_STEPS] < lim)
        cands, dry = {}, set()
        for i in range(max(0, last_ok)):
            v = steps[i + ROLL_STEPS]; s = SA[v - 1]; end = SA[v]; n = 0; hit = []
            while True:
                if roll480(s) == 0: hit.append(n)
                s = _nxt(s); n += 1
                if s == end or n > 600: break
            if n > 600: raise RuntimeError("a step's numbers do not chain")
            if hit: cands[i] = [hit, n]
            if n - 1 in hit: dry.add(i)
        usable = max(0, last_ok)
        seeds = struct.pack(f">{len(steps)}I", *[SA[k] for k in steps])
        out.update(pause=pause, hour17=h17, n_steps=len(steps), step_gaps=gaps, first_step=steps[0], usable_steps=usable,
                   candidates={str(i): c for i, c in cands.items()}, trace_sha=hashlib.sha256(seeds).hexdigest(),
                   seeds_b64=base64.b64encode(seeds).decode(), obs=obs, zero=Z - F)
        rng = random.Random(int(j["f"][:8], 16)); awake_from = 60
        cand = set()
        for i in cands: cand.update((i - 1, i, i + 1))
        pool_ = [i for i in range(awake_from, usable) if i not in cand]
        cand.update(rng.sample(pool_, min(int(j.get("random", 8)), len(pool_))))
        played = []
        for i in sorted(c for c in cand if 0 <= c < usable):
            K = steps[i]
            if K < TAP_LEAD + 6: continue
            busy = [s for s in swings if -70 < K - s < 130]
            sw = swings if not busy else [s + 900 for s in range(0, pause, SWING) if s + 900 < pause]
            if [s for s in sw if -70 < K - s < 130]: played.append({"step": i, "vi": K, "skipped": "next to a swing in both schedules"}); continue
            c = [x for x in cps if x[0] < Z + K - TAP_LEAD - 2 and not busy]
            emu.load_state(c[-1][1] if c else zstate)
            pad.until = 0; pad.ev = {Z + s: "B" for s in sw if s < K - 130}; pad.ev[Z + K - TAP_LEAD] = TAP; pad.ev[Z + K] = "B"
            emu.advance(Z + K - 1 - emu.vi); same = emu.u32(A.RAND_SEED) == SA[K - 1]; t0 = bytes(emu.read(FIELD, 480)); n0 = emu.u32(NUT_BITS) & 1
            emu.advance(2 * ROLL_STEPS + 10)
            got = (emu.u32(NUT_BITS) & 1) and not n0
            played.append({"step": i, "vi": K, "cand": int(i in cands), "dry": int(i in dry), "nut": int(bool(got)), "tilled": int(bytes(emu.read(FIELD, 480)) != t0), "seed_ok": int(same)})
        bad = [p for p in played if "skipped" in p or (p["nut"] and not p["cand"]) or not p["tilled"] or not p["seed_ok"]]
        unplayed = [i for i in cands if not any(p["step"] == i and "skipped" not in p for p in played)]
        nuts = [p["step"] for p in played if p.get("nut")]
        out["played"] = played; out["nut_steps"] = nuts; out["nut_vis"] = [steps[i] for i in nuts]
        out["dry_rule"] = {"agree": sum(1 for p in played if "skipped" not in p and p["nut"] == p["dry"]), "of": sum(1 for p in played if "skipped" not in p)}
        out["g2_play"] = {"ok": not bad and not unplayed, "played": sum(1 for p in played if "skipped" not in p), "candidates": len(cands), "nuts": len(nuts), "unplayed": unplayed[:6], "bad": bad[:6]}
        if len(reps) > 1:
            F2, moved2, stop2 = _to_stop(emu, pad, reps[1], tmp); Z2 = stop2 + ZERO_AFTER_STOP
            z2 = os.path.join(tmp, "z2.st"); emu.save_state(z2); Z2 = emu.vi if emu.vi != Z2 else Z2
            S2, obs2, pause2, _, _ = _trace(emu, pad, Z2, z2, [], tmp)
            d2 = [k for k in SA if SA[k] != S2.get(k)]
            out["g1_routes_agree"] = {"ok": not d2 and pause2 == pause and stop2 - F2 == stop - F and obs2 == obs, "first_diff": d2[:1], "stop": [stop - F, stop2 - F2], "reps": reps}
        else:
            out["g1_routes_agree"] = {"ok": None, "reps": reps}
    finally:
        emu.set_poll_callback(None); _cleanup(tmp)
    return out
