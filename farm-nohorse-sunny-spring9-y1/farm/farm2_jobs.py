"""farm2_jobs.py (2026-12-22): the farm Power Nut, every arrival and every miss, on the emulator. No model is used anywhere here.
Times: k = VIs after Z, Z = Jack's stop at the weed + 17 (the farm page's zero). One game step = 2 VIs (odd k = after a step).
Press step K wins when B comes up at the first poll of VI K + 1 or K + 2; its roll is on the step 54 VIs after K.

morning_job  one farm arrival: the numbers of every step to 5 PM, what the dog shows, the Power Nut steps, the state the page's
             simulator starts from (the first moment from which no sparrow can draw a number any more: animals.c updateSparrow
             decides only on screen, and once it has taken off, state 32, it draws nothing), a second route to the same arrival
tree_job     one Power Nut of one morning: all 15 releases of the half second around it, one line per different future, and on
             each of them every Power Nut again, to 5 PM (sunny: a whole day of attempts)
chain_job    one random day of attempts: any of the next Power Nuts, any frame of its half second, to 5 PM or the Nut (rain)"""
import base64, os, random, struct
from hm64 import addresses as A
from hm64.zigzag import ENT_PLAYER, ENT_DOG
from zigzag_jobs import _tmpdir, _cleanup
import farm_jobs as FJ, farmstate as FS
from vis_jobs import Pad

CODE = "farm2-2 (2026-12-22b)"             # 2: a sample taken before the step's last number is recognised by the game's own flag
END, HOUR17 = 7831, 7831                     # hour 17 on every arrival seen; the job checks it
LAST_K = 7773                                # the last press step whose roll comes before 17:00
HW, UPROLL, NEXT = 14, 62, 58                # half window; Nut bit read this long after the release; B down again
CP = 240                                     # a savestate this often (VIs) while a line runs, to go back to a window


def _nx(s): return (s * 1103515245 + 12345) & 0xFFFFFFFF
def _rng(s, n):                              # getRandomNumberInRange(0, n - 1): two numbers -> (value, new state)
    s = _nx(_nx(s)); return ((((s + 1) & 0xFFFFFFFF) >> 16 & 0x7FFF) * n) >> 15, s


STEP = 0x80205208                            # stepMainLoop (mainLoop.c): 1 while a game step is not finished. Now and then a step ends one VI late; the sample
                                             # then lacks exactly the step's last number, the main loop's rand() (all 2.0 million steps recorded by 2026-12-22)
def full(e): s = e.u32(A.RAND_SEED); return _nx(s) if e.u8(STEP) else s


def norm(D): return tuple((True, 0, 0, 0) if d[0] else (False, bool(d[1]), d[2], d[3]) for d in D)
def drops_now(e): return norm((bool(w[4] or not w[0]), w[1], w[2], w[3]) for w in FS.drops(e))


class Rolls:
    """from the numbers of every step: on which steps would a tilling swing's roll give the Nut (transition.c / player.c: the roll
    comes after the animals' numbers and before the rain drops'; the step's last number is the main loop's rand()).
    step(e, k, now) -> the k of every such step now certain. In the rain a step's numbers can sometimes be shared out between the
    dog and the drops in two ways: then now() is asked, the drops as they are in the game after this step. e = the number after
    the whole step (full(), also when the sample came one VI early). Should a step still not chain, up to 3 are taken together.
    open() = steps still undecided (0 at the end of every line, or the job fails)."""
    def __init__(self, seed, drops, wan):
        self.s, self.w, self.late, self.lates = seed, wan, 0, 0; self.h = [(tuple((bool(w[4] or not w[0]), bool(w[1]), w[2], w[3]) for w in drops or []), [], seed)]

    def _one(self, D, s, k, hits):
        """every way one step can go on from (drops D, number s): (drops, hits, number)"""
        fr, du, lp = self.w or (0, [], 0); q = s; out = []
        for a in range(0, 8 if D else 20, 2):      # a = numbers the animals took (the dog at most 6; no sparrows in the rain)
            c = q; O = []
            for idle, on, f, t in D:
                if idle:
                    v, c = _rng(c, 5); on = False
                    if v == 0: idle, on, f, t = False, True, 0, 0; c = _nx(_nx(_nx(_nx(c))))
                if on:
                    t += 2
                    if t >= du[f]:
                        t = 0; f += 1
                        if f >= fr: f = 0 if lp else fr - 1; idle = True
                O.append((True, on, 0, 0) if idle else (idle, on, f, t))
            out.append((tuple(O), hits + ([k] if _rng(q, 480)[0] == 0 else []), _nx(c))); q = _nx(_nx(q))
        return out

    def open(self): return len({tuple(g) for _, g, _ in self.h}) - 1

    def step(self, e, k, now=None):
        if not self.late and not self.h[0][0] and len(self.h) == 1 and not self.h[0][1] and _nx(self.s) == e:      # dry, only the main loop's number
            hit = _rng(self.s, 480)[0] == 0; self.s = e; self.h = [((), [], e)]; return [k] if hit else []
        H = self.h
        for n in range(self.late + 1):
            kk = k - 2 * (self.late - n); H = [x for D, g, s in H for x in self._one(D, s, kk, g)]
            if len(H) > 4000: raise RuntimeError(f"step {k}: too many ways from {self.s:08x} to {e:08x}, {self.late} steps open")
        new = {(D, tuple(g)): (D, g, s) for D, g, s in H if s == e}
        if not new:
            self.late += 1; self.lates += 1
            if self.late > 3: raise RuntimeError(f"the numbers of step {k} do not chain ({self.s:08x} to {e:08x})")
            return []
        if len(new) > 1 and now:
            w = now(); same = {q: x for q, x in new.items() if norm(x[0]) == w}; new = same or new
        self.late = 0; self.s = e; self.h = list(new.values()); g0 = self.h[0][1]
        if all(g == g0 for _, g, _ in self.h): self.h = [(D, [], s) for D, _, s in self.h]; return g0
        return []


def claim(d, what, job):
    """what (one future) belongs to the first job that reaches it; a job cut half way finds its own claims again"""
    p = os.path.join(d, what[:2]); os.makedirs(p, exist_ok=True); p = os.path.join(p, what)
    try:
        fd = os.open(p, os.O_CREAT | os.O_EXCL | os.O_WRONLY); os.write(fd, job.encode()); os.close(fd); return True
    except FileExistsError:
        with open(p) as f: return f.read() == job


def pack(rows, id_, **more):
    v = [[r[0], r[2], r[3]] for i, r in enumerate(rows) if not i or r[2:] != rows[i - 1][2:]]
    return {"id": id_, "k0": rows[0][0] if rows else None, "n": len(rows), "seeds": base64.b64encode(struct.pack(f">{len(rows)}I", *[r[1] for r in rows])).decode(), "vis": v, **more}


class Run:
    """one emulator on one morning: B held between releases, rows recorded, savestates every CP VIs to go back"""
    def __init__(self, emu, tmp, rep):
        self.e, self.tmp, self.n = emu, tmp, 0; F, m, stop = FJ._to_stop(emu, FJ._Pad(emu), rep, tmp); self.F, self.stop, self.Z = F, stop - F, stop + 17
        self.pad = Pad(emu); self.pad.until = 0; emu.set_poll_callback(self.pad)

    @property
    def k(self): return self.e.vi - self.Z
    def to(self, k): self.e.advance(max(0, self.Z + k - self.e.vi))
    def save(self):
        p = os.path.join(self.tmp, f"s{self.n}.st"); self.n += 1; self.e.save_state(p); return (self.k, p)
    def load(self, s): self.pad.ev = [(0, 1 << 30, "B")]; self.e.load_state(s[1])                  # B down while the state loads
    def drop(self, s):
        for x in (s[1], s[1] + ".json"):
            if os.path.exists(x): os.remove(x)
    def row(self): e = self.e; return (self.k, e.u32(A.RAND_SEED), e.u16(ENT_DOG + 0x54), e.u8(ENT_DOG + 0x67))
    def full(self): return full(self.e)
    def nut(self): return self.e.u32(FJ.NUT_BITS) & 1
    def start(self, t0): self.pad.ev = [(self.Z + t0, self.Z + t0 + 6, "R"), (self.Z + t0 + 24, 1 << 30, "B")]
    def release(self, base, up):              # from a savestate with B down: let go in VI up, B down again NEXT later
        self.load(base); self.pad.ev = [(0, self.Z + up, "B"), (self.Z + up + NEXT, 1 << 30, "B")]

    def follow(self, rolls, first, stop=END, want=None, every=CP):
        """run on from here to `stop` -> rows, [(K, savestate before its half second)] of every Nut step K >= first"""
        rows, wins, hit = [], [], []; r0 = self.row(); assert self.full() == rolls.s, "the line does not start on its numbers"

        def take():                          # the step just made, once
            k = self.k
            if k & 1 and k > r0[0] and (not rows or k > rows[-1][0]):
                assert k == (rows[-1][0] if rows else r0[0]) + 2, "a step was missed"
                rows.append(self.row()); hit.extend(q - 54 for q in rolls.step(self.full(), k, lambda: drops_now(self.e)) if first <= q - 54 <= LAST_K)

        def save():
            assert self.k & 1, "a savestate in the middle of a step"
            x = self.save(); assert self.k & 1 == 0 or self.k == (rows[-1][0] if rows else r0[0]), "a savestate used up a step"; return x
        ring = [save()]
        while self.k < stop:
            nxt = min(stop, ring[-1][0] + every | 1)                     # odd: right after a step; the VI a savestate uses up is then an even one

            def pred(e):
                if e.u16(ENT_PLAYER + 0x6A) & 0x40: return True
                take(); return e.vi - self.Z >= nxt
            self.e.advance_until(pred, 9000)
            now, hit[:] = list(hit), []
            for K in now:
                b = [s for s in ring if s[0] <= K - HW - 3]
                if b: wins.append((K, b[-1]))
            if self.e.u16(ENT_PLAYER + 0x6A) & 0x40: break
            if want and len(wins) >= want: break
            if self.k < stop:
                ring.append(save()); keep = {id(w[1]) for w in wins}
                while len(ring) > 1 and ring[1][0] <= self.k - 54 - HW - 5 - every - 60:
                    o = ring.pop(0)
                    if id(o) not in keep: self.drop(o)
        assert not rolls.open(), "a roll stayed undecided"
        keep = {id(w[1]) for w in wins}
        for s in ring:
            if id(s) not in keep: self.drop(s)
        return rows, wins


def morning_job(emu, j):
    tmp = _tmpdir(); out = {"f": j["f"], "code": CODE, "reps": j["reps"]}
    try:
        R = Run(emu, tmp, j["reps"][0]); R.to(63); key = FS.key(emu); out.update(stop=R.stop, farm_vi=R.F, key=key, clock=[emu.u8(A.HOUR), emu.u8(A.MINUTES), emu.u8(A.SECONDS)])
        out["first"] = claim(j["claims"], "m" + key, j["f"])
        if out["first"]:
            out["birds"] = FS.birds(emu); out["st63"] = FS.state(emu); wd = FS.world(emu); rows = [R.row()]
            out.update(season=emu.u8(A.SEASON), weather=emu.u8(A.WEATHER), tool=emu.u8(A.PLAYER + 0x1D), nut_bits=emu.u32(FJ.NUT_BITS), world=wd, field=bytes(emu.read(FJ.FIELD, 480)).hex())
            last = {"awake": FS.sparrows_awake(emu), "k": 63, "st": out["st63"]}; got = {}; ro = Rolls(out["st63"]["seed"], out["st63"].get("ws"), wd["wan"]); hits = []; late = []

            def pred(e):
                k = e.vi - R.Z
                if e.u16(ENT_PLAYER + 0x6A) & 0x40: got["pause"] = k; return True
                if "h17" not in got and e.u8(A.HOUR) >= 17: got["h17"] = k
                if k & 1:
                    rows.append(R.row()); hits.extend(ro.step(R.full(), k, lambda: drops_now(e))); late.extend([k] * (e.u8(STEP) != 0)); w = FS.sparrows_awake(e)
                    if last["awake"] and not w: last["k"], last["st"] = k, FS.state(e)
                    last["awake"] = w
                return False
            emu.advance_until(pred, 9000); tok, st = (None, None) if last["awake"] else (last["k"], last["st"])
            assert not ro.open(), "a roll stayed undecided"
            nuts = [q - 54 for q in hits]; out["late_samples"] = late
            out.update(pack(rows, j["f"]), tok=tok, st=st, hour17=got.get("h17"), pause=got.get("pause"), nuts=[K for K in nuts if 0 < K <= LAST_K])
        if len(j["reps"]) > 1:
            Q = Run(emu, tmp, j["reps"][1]); Q.to(63); out["second"] = [Q.stop, FS.key(emu)]
    finally:
        emu.set_poll_callback(None); _cleanup(tmp)
    return out


def tree_job(emu, j):
    """j: rep, f, tok, st (state at tok), K (the top window); -> lines [{id, path [[K, d] ...], ...}], wins [[path length, line id, K, Nut came, [[ds, child id, new here] ...]]]"""
    tmp = _tmpdir(); out = {"id": j["id"], "f": j["f"], "K": j["K"], "lines": [], "wins": [], "code": CODE}; seen = set()
    try:
        R = Run(emu, tmp, j["rep"]); wan = j["wan"]; t0 = j["tok"] + 4

        def window(lid, path, K, base):
            R.load(base); R.pad.ev = [(0, 1 << 30, "B")]; R.to(K - HW - 1); b = R.save(); kc = K + HW + 2 + UPROLL + 1; kc += 1 - kc % 2; by = {}; nut = 0; other = []
            for d in range(-7, 8):
                R.release(b, K + 2 + 2 * d); R.to(kc)
                if R.nut():
                    if d == 0: nut = 1
                    else: other.append(d)
                    continue
                by.setdefault(FS.key(emu), []).append(d)
            kids = []
            for q, ds in by.items():
                cid = f"{kc}.{q}"; new = cid not in seen and claim(j["claims"], "t" + cid, j["id"]); seen.add(cid); kids.append([ds, cid, int(new)])
            out["wins"].append([len(path), lid, K, nut, kids, other])
            for ds, cid, new in kids:
                if not new: continue
                d = ds[len(ds) // 2]; up = K + 2 + 2 * d; R.release(b, up); R.to(up + 60 + 1 - (up + 60) % 2)
                line(cid, path + [[K, d]], up + 60 + HW + 3)
            R.drop(b)

        def line(lid, path, first):
            s = R.row(); s0 = R.full()
            if R.k >= END: out["lines"].append(pack([], lid, path=path)); return
            rows, wins = R.follow(Rolls(s0, FS.drops(emu) or None, wan), first); out["lines"].append(pack([s] + rows, lid, path=path))
            for K, base in wins: window(lid, path, K, base)
            for s in {w[1][1]: w[1] for w in wins}.values(): R.drop(s)
        R.start(t0); R.to(max(t0 + 26, j["K"] - HW - 4)); b0 = R.save(); window("m" + j["f"], [], j["K"], b0)
    finally:
        emu.set_poll_callback(None); _cleanup(tmp)
    return out


def chain_job(emu, j):
    """j: rep, f, tok, seed -> the numbers of the whole day with its releases [[K, d, release VI, Nut]]"""
    tmp = _tmpdir(); rnd = random.Random(j["seed"]); out = {"id": j["id"], "f": j["f"], "code": CODE}; rows, rels = [], []
    try:
        R = Run(emu, tmp, j["rep"]); t0 = j["tok"] + 4; R.start(t0); R.to(j["tok"]); rows.append(R.row()); R.to(t0 + 27 + (t0 + 27 + 1) % 2); first = t0 + 26 + HW + 3
        # numbers between the start state and the first savestate
        s0 = R.row(); more, _ = [], None
        while True:
            want = rnd.choice((1, 1, 2, 3)); ro = Rolls(R.full(), FS.drops(emu) or None, j["wan"]); a = R.row(); got, wins = R.follow(ro, first, want=want)
            if not wins: rows += [a] + got; break
            K, base = wins[min(want, len(wins)) - 1]; d = 0 if rnd.random() < 0.12 else rnd.randint(-7, 7); up = K + 2 + 2 * d
            rows += [a] + [r for r in got if r[0] < up]; R.release(base, up); R.to(up + UPROLL + 1 - (up + UPROLL) % 2); n = R.nut(); rels.append([K, d, up, n])
            for w in wins: R.drop(w[1])
            if n: rows.append(R.row()); break
            first = up + 60 + HW + 3
    finally:
        emu.set_poll_callback(None); _cleanup(tmp)
    out["rels"] = rels; out["hold_from"] = j["tok"] + 28; u = {r[0]: r for r in rows}; ks = sorted(u); out["ks"] = [ks[0]] + [b - a for a, b in zip(ks, ks[1:])] if any(b - a != 2 for a, b in zip(ks, ks[1:])) else None
    out.update(pack([u[k] for k in ks], j["id"])); return out
