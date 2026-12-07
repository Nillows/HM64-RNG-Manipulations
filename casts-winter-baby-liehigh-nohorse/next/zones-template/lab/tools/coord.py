"""Two (or more) machines on one job list, coordinated through small text files (2026-11-25).

The campaign cuts its full, ordered job list into numbered blocks. A machine works the blocks from the top down
(order "up": block 0, 1, 2 ...), from the bottom up (order "down": last block first) or from the middle outwards,
alternating sides (order "middle"), and stops when every block is done by somebody. Any number of machines. Each machine writes ONLY its own file in the shared folder:

    <dir>/<campaign>/<machine>.claims      lines:  list <sha1> <jobs> <blocks> | claim <b> <t> | done <b> <t> |
                                                   drop <b> <t> | hb <t>

A host-side script (tools/hm64_coord_sync.sh) copies these files to and from a git branch and writes <dir>/.sync_ok
(the time of its last successful round). Without that script the folder is simply local: one machine, same results.
Two machines that claim the same block at the same moment: the smaller machine name keeps it, the other drops it.
A claim whose machine has shown no sign of life for HM64_COORD_STALE_MIN minutes (default 30; 90 before 2026-12-01:
a working machine writes a heartbeat at least every 4 min) may be taken over.
Running a block twice is harmless (the lab is deterministic; results are keyed by job tag).

2026-12-06 job board (Thomas: "they just grab whatever bag ... is available on the skid"): order "any" (the default when
HM64_COORD_ORDER is empty or "any"): no direction; a machine takes from the front of the list, starting at a random
one of the first few free blocks so two machines do not claim the same block in the same minute. up / down / middle
still work for runners made before. HM64_COORD_NOWAIT=1 (the job board): a machine that finds every block left held
by others does not wait for them; the shared runners return 5 ("skid empty") and the machine goes on to other work.
list_status(root, name): done / held / free blocks of a list from the claim files alone (no job list needed).

2026-12-06c a machine that left the pool (Thomas: "add some logic to detect when this happens so the other two, or 1,
contextually knows that work has to get done ... a check on the other house for missing chunks on the github"): a part
marked done whose rows never reached GitHub can be REOPENED by any machine with a line "redo <b> <t>" in its own file.
A "done" older than the newest "redo" of its block no longer counts; the part is free again and is cast by whoever takes
it (Coord.reopen decides, at the end of a stage: rows missing + every machine that marked the part done silent on the
whole of lab-coord for HM64_JB_LOST_MIN minutes, default 60). last_seen(root): each machine's newest line anywhere
(lists and _pool/<machine>.claims, the pool's sign of life, written every few minutes even while idle).
"""
import hashlib
import os
import random
import time
from pathlib import Path


class Coord:
    def __init__(self, folder, campaign, machine, order="up", nblocks=50, now=time.time, sleep=time.sleep):
        order = order or "any"
        if order in ("none", "topdown", "bottomup", "middleout"):
            order = {"none": "any", "topdown": "up", "bottomup": "down", "middleout": "middle"}[order]
        if order not in ("up", "down", "middle", "any"):
            raise SystemExit(f"STOP: order must be any, up, down or middle (got {order})")
        if not machine or any(c in machine for c in " /\\\n"):
            raise SystemExit(f"STOP: bad machine name {machine!r}")
        self.root = Path(folder)
        self.dir = self.root / campaign
        self.dir.mkdir(parents=True, exist_ok=True)
        self.me, self.order, self.nb_want = machine, order, max(1, int(nblocks))
        self.mine = self.dir / f"{machine}.claims"
        self.now, self.sleep = now, sleep
        self.stale = 60 * float(os.environ.get("HM64_COORD_STALE_MIN", "30") or 30)
        self.wait_sync = float(os.environ.get("HM64_COORD_SYNC_WAIT_S", "180") or 180)
        self.sig = None
        self.blocks = []
        self.nowait = os.environ.get("HM64_COORD_NOWAIT", "0") == "1"
        self._rnd = random.Random()

    def order_free(self, free):
        """The free blocks in the order this machine takes them (2026-12-06: "any" = from the front, starting at a
        random one of the first few, so machines that look at the same moment pick different blocks)."""
        free = sorted(free)
        if self.order == "middle":
            mid = (len(self.blocks) - 1) / 2
            return sorted(free, key=lambda x: (abs(x - mid), x))
        if self.order == "down":
            return free[::-1]
        if self.order == "any" and len(free) > 1:
            alive = 1 + sum(1 for st in self.others().values() if self.now() - st["seen"] <= self.stale)
            k = min(len(free), 2 * alive + 1)
            s = self._rnd.randrange(k)
            return free[s:] + free[:s]
        return free

    # ---- files
    def _write(self, line):
        with self.mine.open("a") as f:
            f.write(line + "\n")
            f.flush()
            os.fsync(f.fileno())

    @staticmethod
    def _parse(path):
        st = {"list": None, "b": {}, "seen": 0.0, "old": set(), "first": None, "redo": {}, "stuck": {}}
        try:
            lines = path.read_text().splitlines()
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
                    if len(p) > 3 and p[3] == "old":
                        st["old"].add(int(p[1]))
                    elif st["first"] is None:
                        st["first"] = float(p[2])
                elif p[0] == "hb":
                    st["seen"] = max(st["seen"], float(p[1]))
                elif p[0] == "redo":                     # 2026-12-06c: this part is reopened (see the module notes)
                    b, tr = int(p[1]), float(p[2])
                    st["redo"][b] = max(st["redo"].get(b, 0.0), tr)
                    st["seen"] = max(st["seen"], tr)
                    if len(p) > 3 and p[3] == "stuck":       # 2026-12-07a: reopened because the rows never came (owner alive)
                        st["stuck"][b] = max(st["stuck"].get(b, 0.0), tr)
            except (IndexError, ValueError):
                continue
        return st

    def redo_times(self):
        """{block: newest redo time} over every machine's file of this list, this machine's own included."""
        return _redo_of([self._parse(p) for p in sorted(self.dir.glob("*.claims"))])

    def stuck_times(self):
        """2026-12-07a: {block: newest "stuck" redo time} - parts reopened because their owner's rows never reached
        lab-data although it is alive. The owner does not announce such a part done again from its own rows (they may
        never go up: overnight 2026-12-06/07 the helpers' uploads failed for hours); the other machines cast it."""
        out = {}
        for p in sorted(self.dir.glob("*.claims")):
            for b, tr in self._parse(p)["stuck"].items():
                out[b] = max(out.get(b, 0.0), tr)
        return out

    def announce_ok(self, b, mine, redo, stuck):
        """Announce part b done from this machine's own rows? Not when its own done is older than a "stuck" reopening."""
        if mine.get(b, ("", 0))[0] == "done" and mine[b][1] > redo.get(b, -1.0):
            return False                                  # already done here, after any reopening
        if b in stuck and (mine.get(b, ("", 0))[0] == "done") and mine[b][1] < stuck[b]:
            return False                                  # its rows never came: the others cast it again
        return True

    def others(self):
        out = {}
        for p in sorted(self.dir.glob("*.claims")):
            if p.name != self.mine.name:
                out[p.name[:-7]] = self._parse(p)
        return out

    def synced_at(self):
        try:
            return float((self.root / ".sync_ok").read_text().split()[0])
        except (OSError, ValueError, IndexError):
            return None

    # ---- the job list
    def set_jobs(self, keys):
        """keys: the tags of the FULL job list, in order. Returns the blocks (lists of indexes)."""
        n = len(keys)
        self.keys = list(keys)
        nb = min(self.nb_want, max(1, n))
        size = -(-n // nb) if n else 1
        self.blocks = [list(range(i, min(n, i + size))) for i in range(0, n, size)] or [[]]
        self.sig = (hashlib.sha1("\n".join(keys).encode()).hexdigest(), n, len(self.blocks))
        for m, st in self.others().items():
            if st["list"] and st["list"] != self.sig:
                raise SystemExit(f"STOP: {m} works on another job list ({st['list'][1]} jobs in {st['list'][2]} blocks, "
                                 f"this machine {n} in {len(self.blocks)}): not the same campaign, plan or lab code. "
                                 "Nothing was run.")
        if self._parse(self.mine)["list"] != self.sig:
            self._write(f"list {self.sig[0]} {self.sig[1]} {self.sig[2]}")
        return self.blocks

    def heartbeat(self):
        self._write(f"hb {self.now():.0f}")

    def mark_done(self, b, old=False):
        """old=True: work done before this start (announced only; not counted in the pool's speed)."""
        self._write(f"done {b} {self.now():.0f}" + (" old" if old else ""))

    def pool(self, window=1800.0):
        """Speed of every machine on this list over the last `window` s and the time left for the whole list:
        {"machines": {name: jobs/min}, "rate": jobs/min, "left": jobs nobody has finished, "eta_s": seconds or None}."""
        t = self.now()
        allm = dict(self.others())
        allm[self.me] = self._parse(self.mine)
        redo = _redo_of(allm.values())
        done, per = set(), {}
        for m, st in allm.items():
            jobs = 0
            for b, (what, tc) in st["b"].items():
                if what != "done" or b >= len(self.blocks) or tc <= redo.get(b, -1.0):
                    continue
                done.add(b)
                if b not in st["old"] and t - tc <= window:
                    jobs += len(self.blocks[b])
            if st["first"] is None or t - st["seen"] > self.stale:
                continue
            span = max(120.0, min(window, t - st["first"]))
            per[m] = jobs / span * 60.0
        left = sum(len(ix) for b, ix in enumerate(self.blocks) if b not in done)
        rate = sum(per.values())
        return {"machines": per, "rate": rate, "left": left, "eta_s": (left / rate * 60.0) if rate > 0 else None}

    def campaign(self, prefix, expect_lists=0):
        """All lists of this campaign any machine has opened (folders named <prefix>...): jobs left in them, and how
        many lists are not opened yet. {"opened", "expected", "left", "avg_jobs", "unopened"}"""
        opened = left = total = 0
        # 2026-12-06d: only lists of the same kind as this one (cast lists, or dog-watch phase-3 lists); the bags
        # (dw1, dwasm, nutplan) and the other kind were counted too ("10 of 4 lists opened")
        kind = next((k for k in (".FD_casts_b", ".dw.") if k in self.dir.name), "")
        for d in sorted(p for p in self.root.iterdir() if p.is_dir() and p.name.startswith(prefix) and kind in p.name):
            sig, done = None, set()
            sts = [self._parse(f) for f in d.glob("*.claims")]
            redo = _redo_of(sts)
            for st in sts:
                sig = sig or st["list"]
                done |= {b for b, (what, tc) in st["b"].items() if what == "done" and tc > redo.get(b, -1.0)}
            if not sig:
                continue
            _, jobs, nb = sig
            size = -(-jobs // nb) if nb else jobs
            got = sum(min(size, max(0, jobs - b * size)) for b in done if b < nb)
            opened += 1; total += jobs; left += max(0, jobs - got)
        avg = total / opened if opened else 0
        return {"opened": opened, "expected": expect_lists, "left": left, "avg_jobs": avg,
                "unopened": max(0, expect_lists - opened) if expect_lists else 0}

    def _state(self):
        t = self.now()
        done, held = set(), {}
        redo = self.redo_times()
        for m, st in self.others().items():
            if st["list"] and st["list"] != self.sig:
                raise SystemExit(f"STOP: {m} now works on another job list. Stopping here.")
            alive = t - st["seen"] <= self.stale
            for b, (what, tc) in st["b"].items():
                if what == "done":
                    if tc > redo.get(b, -1.0):            # a done older than a reopening of its part does not count
                        done.add(b)
                elif what == "claim" and alive:
                    # 2026-12-06: the EARLIEST claim of the others (same second: the smaller name). Before, the last
                    # machine read overwrote the others, so with three machines claiming one block at the same moment
                    # two of them could each find the third "behind" them and both keep it (seen in the job-board test).
                    cur = held.get(b)
                    if cur is None or (tc, m) < (cur[1], cur[0]):
                        held[b] = (m, tc)
        return done, held

    def next_block(self, local_done):
        """The next block for this machine: ('run', b) | ('wait', n) other machines still hold n blocks | ('end', 0)."""
        while True:
            done, held = self._state()
            left = [b for b in range(len(self.blocks)) if b not in done and b not in local_done]
            free = [b for b in left if b not in held]
            if not left:
                return "end", 0
            if not free:
                return "wait", len(left)
            b = self.order_free(free)[0]
            t0 = self.now()
            self._write(f"claim {b} {t0:.0f}")
            if self.synced_at() is not None:              # a sync script is running: let the claim travel first
                lim = t0 + self.wait_sync
                while (self.synced_at() or 0) < t0 + 1 and self.now() < lim:
                    self.sleep(5)
                # one more round so the other machine's claim of the same moment has arrived too
                t1 = self.now()
                while (self.synced_at() or 0) < t1 + 1 and self.now() < lim:
                    self.sleep(5)
            done, held = self._state()
            # the earlier claim keeps the block (same second: the smaller name) - the rolling worker's rule (2026-12-06;
            # before: the smaller name alone, which kept a late claim over an earlier one)
            if b in done or (b in held and (held[b][1], held[b][0]) < (float(f"{t0:.0f}"), self.me)):
                self._write(f"drop {b} {self.now():.0f}")
                continue
            return "run", b


def list_status(root, name, stale_min=None, now=None):
    """The state of one shared list from its claim files alone (2026-12-06, the job board's quick look):
    {"opened": bool, "jobs": n, "blocks": n, "done": n, "held": n (alive claims, not done), "free": n}.
    A list nobody has opened yet: opened False, the rest 0."""
    d = Path(root) / name
    now = now if now is not None else time.time()
    stale = 60 * float(stale_min if stale_min is not None else (os.environ.get("HM64_COORD_STALE_MIN", "30") or 30))
    sig, done, held = None, set(), {}
    sts = [(p, Coord._parse(p)) for p in sorted(d.glob("*.claims"))] if d.is_dir() else []
    redo = _redo_of(st for _, st in sts)
    for p, st in sts:
        sig = sig or st["list"]
        alive = now - st["seen"] <= stale
        for b, (what, tc) in st["b"].items():
            if what == "done":
                if tc > redo.get(b, -1.0):
                    done.add(b)
            elif what == "claim" and alive:
                held[b] = p.name[:-7]
    if not sig:
        return {"opened": False, "jobs": 0, "blocks": 0, "done": 0, "held": 0, "free": 0}
    nb = sig[2]
    done = {b for b in done if b < nb}
    hb = {b for b in held if b < nb and b not in done}
    return {"opened": True, "jobs": sig[1], "blocks": nb, "done": len(done), "held": len(hb),
            "free": nb - len(done) - len(hb)}


def _redo_of(sts):
    """{block: newest redo time} over parsed claim files."""
    out = {}
    for st in sts:
        for b, tr in st.get("redo", {}).items():
            out[b] = max(out.get(b, 0.0), tr)
    return out


def _last_time(path, tail=4096):
    """The newest time in a claim file (its last lines; every line but "list" carries one)."""
    try:
        with open(path, "rb") as f:
            f.seek(0, 2)
            n = f.tell()
            f.seek(max(0, n - tail))
            lines = f.read().decode("utf-8", "replace").splitlines()
    except OSError:
        return 0.0
    best = 0.0
    for ln in lines[-40:]:
        p = ln.split()
        try:
            if p[0] == "hb":
                best = max(best, float(p[1]))
            elif p[0] in ("claim", "done", "drop", "redo"):
                best = max(best, float(p[2]))
        except (IndexError, ValueError):
            continue
    return best


def last_seen(root):
    """{machine: its newest line anywhere in the coord folder} - every list and _pool/<machine>.claims (2026-12-06c)."""
    out = {}
    for p in Path(root).glob("*/*.claims"):
        m = p.name[:-7]
        out[m] = max(out.get(m, 0.0), _last_time(p))
    return out


def reopen(C, have, lost_min=None, stuck_h=None, dry=False):
    """The end-of-stage check of one list (2026-12-06c). C: a Coord with set_jobs done (the list's full job keys);
    have: the keys whose rows are on GitHub / here. For each part with rows missing:
      not done (after any reopening) -> "open": being cast or free, the normal work does it;
      done by machines that are all LOST (no line anywhere on lab-coord for lost_min) -> reopened ("redo" line);
      done by a machine that is alive -> "waiting" for its upload, unless the whole list was complete stuck_h hours ago
        (an upload that never comes), then reopened too.
    This machine's own "done" with its rows missing here counts as lost (its rows are gone).
    -> {"missing": [parts], "reopened": [parts], "waiting": {part: [machines]}, "open": [parts], "lost": [machines]}"""
    lost_s = 60 * float(lost_min if lost_min is not None else (os.environ.get("HM64_JB_LOST_MIN", "60") or 60))
    stuck_s = 3600 * float(stuck_h if stuck_h is not None else (os.environ.get("HM64_JB_STUCK_H", "6") or 6))
    t = C.now()
    seen = last_seen(C.root)
    files = dict(C.others())
    files[C.me] = C._parse(C.mine)
    redo = _redo_of(files.values())
    owners, last_done = {}, {}
    for m, st in files.items():
        for b, (what, tc) in st["b"].items():
            if what == "done" and tc > redo.get(b, -1.0) and b < len(C.blocks):
                owners.setdefault(b, []).append(m)
                last_done[b] = max(last_done.get(b, 0.0), tc)
    complete = len(last_done) == len(C.blocks) and C.blocks
    stuck = bool(complete) and t - max(last_done.values()) > stuck_s
    lost = sorted(m for m in files if m != C.me and t - seen.get(m, 0.0) > lost_s)
    rep = {"missing": [], "reopened": [], "waiting": {}, "open": [], "lost": lost}
    for b, ix in enumerate(C.blocks):
        if all(C.keys[i] in have for i in ix):
            continue
        rep["missing"].append(b)
        ow = owners.get(b, [])
        if not ow:
            rep["open"].append(b)
            continue
        alive = [m for m in ow if m != C.me and m not in lost]
        if alive and not stuck:
            rep["waiting"][b] = alive
            continue
        if not dry:
            C._write(f"redo {b} {t:.0f}" + (" stuck" if alive else ""))   # 2026-12-07a: stuck = its owner is alive
        rep["reopened"].append(b)
    return rep
