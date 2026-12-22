"""vis_jobs.py: per farm line, what the dog shows on screen (lab's obs_pack) and human-length inputs played (hold_job)."""
import os, hashlib, struct
from hm64 import addresses as A
from hm64.route import _stick
from hm64.zigzag import ENT_PLAYER, ENT_DOG, sparrow_part
from zigzag_jobs import _tmpdir, _cleanup, dog_visible, obs_pack
import farm_jobs as FJ

class Pad:
    def __init__(self, emu): self.emu, self.until, self.ev = emu, 0, []
    def __call__(self, n):
        v = self.emu.vi + 1
        if v <= self.until: return _stick("DR")
        for a, b, name in self.ev:
            if a <= v < b: return _stick(name)
        return 0

def vis_job(emu, j):
    tmp = _tmpdir(); pad0 = FJ._Pad(emu); out = {"line": j["line"], "checks": []}
    try:
        F, moved, stop = FJ._to_stop(emu, pad0, j["rep"], tmp); Z = stop + FJ.ZERO_AFTER_STOP
        z = os.path.join(tmp, "z.st"); emu.save_state(z); Z = emu.vi if emu.vi != Z else Z
        pad = Pad(emu); emu.set_poll_callback(pad)
        rows, S, pause, ent = [], {}, None, ENT_DOG
        while emu.vi < Z + FJ.N_MAX:
            emu.advance(1); k = emu.vi - Z; S[k] = emu.u32(A.RAND_SEED)
            if emu.u16(ENT_PLAYER + 0x6A) & 0x40: pause = k; break
            rows.append((k, emu.u16(ent + 0x54), emu.u16(ent + 0x56), emu.u8(ent + 0x67), S[k], emu.u8(A.DOG + 0x17), emu.u8(A.DOG + 0x18),
                         emu.u8(A.DOG + 0x1A), round(emu.f32(ent + 0x28), 1), round(emu.f32(ent + 0x30), 1), bool(dog_visible(emu))))
        ks = sorted(S); steps = [k for i, k in enumerate(ks) if i and S[k] != S[ks[i - 1]]]
        o = obs_pack(rows)
        out.update(pause=pause, trace_sha=hashlib.sha256(struct.pack(f">{len(steps)}I", *[S[k] for k in steps])).hexdigest(),
                   vis=o["vis"], shown=o["shown"], pos=o["pos"], grid=o["grid"], dog=o["dog"])
        for K, lead, hr, hb, shift in j.get("taps", []):
            # Right held hr VIs from K - lead; B held hb VIs so that it is up from VI K + 2 + shift on (campaign press = hb 2, shift 0)
            emu.load_state(z); pad.until = 0; b1 = Z + K + 2 + shift; b0 = b1 - hb; r0 = Z + K - lead
            wake = [Z + s for s in range(FJ.SWING, K, FJ.SWING) if Z + s + 130 < min(r0, b0)]
            pad.ev = [(s, s + 2, "B") for s in wake] + [(r0, r0 + hr, "R"), (b0, b1, "B")]
            emu.advance(min(r0, b0) - 2 - emu.vi); t0 = bytes(emu.read(FJ.FIELD, 480)); n0 = emu.u32(FJ.NUT_BITS) & 1
            same = True
            while emu.vi < Z + K + 50:
                emu.advance(1); k = emu.vi - Z
                if emu.u32(A.RAND_SEED) != S[k]: same = False
            jk = round(emu.f32(ENT_PLAYER + 0x30), 2)
            emu.advance(2 * FJ.ROLL_STEPS + 14 - 50 + max(0, shift) + 4)
            out["checks"].append([K, lead, hr, hb, shift, int(same), int(bytes(emu.read(FJ.FIELD, 480)) != t0), int(bool(emu.u32(FJ.NUT_BITS) & 1) and not n0), jk])
    finally:
        emu.set_poll_callback(None); _cleanup(tmp)
    return out
