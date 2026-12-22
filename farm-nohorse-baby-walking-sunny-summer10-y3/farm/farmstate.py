"""farmstate.py: what the farm page's simulator needs, read out of the game's memory: the dog, the rain drops, the ground, the
sprite animations and the camera's grid (offsets: farmdata.py of 2026-12-21, jsport_capture_lines.py; checked on the emulator)."""
import struct
from hm64 import addresses as A
from hm64.zigzag import MISC_ANIMALS, MISC_SIZE, WEATHER_SPRITES, WEATHER_SPRITE_SIZE, MAX_WEATHER_SPRITES, line_hash, sparrow_part
MM = 0x8013DC40; EP = 0x801FC160; ED = EP + 0x6C; GS = 0x801FD630; DOG = 0x801886B0; SPR = 0x9C


def anim(e, table, idx, loop, cap=64):
    d = table + e.u32(table + idx * 4); raw = e.read(d, 8); total = raw[4] | raw[5] << 8
    if total == 0 or total > cap: return None
    p, durs = d + 8, []
    for _ in range(total):
        h0, h1 = e.u16(p), e.u16(p + 2); durs.append(h1 >> 8); p += 4 + (((h0 & 0xFF) << 8) | (h0 >> 8)) * 8
    return [total, durs, 1 if loop else 0]


def drops(e):
    """per active drop, in the game's order: [started, on, frame, tick, cycle ended]"""
    o = []
    for i in range(MAX_WEATHER_SPRITES):
        b = WEATHER_SPRITES + i * WEATHER_SPRITE_SIZE; fl = e.u8(b + 0x10)
        if fl & 1:
            s = GS + e.u16(b + 0x0C) * SPR; wf = e.u16(s + 0x9A); o.append([bool(fl & 2), bool(wf & 2), e.u8(s + 0x90), e.u8(s + 0x91), bool(wf & 0x40)])
    return o


def drop_anim(e):
    for i in range(MAX_WEATHER_SPRITES):
        b = WEATHER_SPRITES + i * WEATHER_SPRITE_SIZE
        if e.u8(b + 0x10) & 1:
            s = GS + e.u16(b + 0x0C) * SPR
            if e.u32(s): return anim(e, e.u32(s), e.u16(b + 0x0E), False)
    return None


def birds(e):
    o = []
    for i in range(7):
        a = MISC_ANIMALS + i * MISC_SIZE
        if e.u16(a + 0x18) & 1: o.append([i, e.u8(a + 0x15)])
    return o


def sparrows_awake(e):
    """a sparrow that can still draw numbers: on screen and not yet taken off (animals.c updateMiscAnimal / updateSparrow)"""
    for i in range(7):
        a = MISC_ANIMALS + i * MISC_SIZE
        if e.u16(a + 0x18) & 1 and e.u8(a + 0x15) == 11 and e.u8(a + 0x0F) != 32 and e.u16(A.ENTITIES + e.u16(a + 0x0C) * A.ENTITY_SIZE + 0x56) != 0xFFFF: return True
    return False


def state(e):
    seed = e.u32(A.RAND_SEED); seed = seed * 1103515245 + 12345 & 0xFFFFFFFF if e.u8(0x80205208) else seed       # stepMainLoop: a step not finished lacks its last number (farm2_jobs.full)
    spr = GS + e.u16(ED + 0x52) * SPR; sf = e.u16(spr + 0x9A); nx = e.u16(ED + 0x56); s = {
        'seed': seed, 'dog': [e.u8(DOG + 0x17), e.u8(DOG + 0x18), e.u8(DOG + 0x19), e.u8(DOG + 0x1A), e.u16(DOG + 0x1E), e.u16(ED + 0x54)], 'xz': [e.u32(ED + 0x28), e.u32(ED + 0x30)],
        'dspr': [bool(sf & 2), e.u8(spr + 0x90), e.u8(spr + 0x91), bool(sf & 0x40), None if nx == 0xFFFF else nx], 'jack': [e.u32(EP + 0x28), e.u32(EP + 0x30)], 'clock': [e.u8(A.HOUR), e.u8(A.MINUTES), e.u8(A.SECONDS)]}
    w = drops(e)
    if w: s['ws'] = w
    return s


def key(e):
    """two mornings with one key at one moment have one future: numbers, dog, drops, sparrows, clock"""
    import hashlib
    return hashlib.blake2b(line_hash(e).encode() + sparrow_part(e) + bytes([e.u8(A.HOUR), e.u8(A.MINUTES), e.u8(A.SECONDS)]), digest_size=10).hexdigest()


def world(e):
    g = MM + 0x24; gp = e.u32(g); w, h = e.u8(g + 0xA), e.u8(g + 0xB); raw = e.read(gp, 2 * w * h)
    grid = [raw[2 * i] | raw[2 * i + 1] << 8 for i in range(w * h)]; grid2 = [raw[2 * i] << 8 | raw[2 * i + 1] for i in range(w * h)]
    if max(grid) > max(grid2): grid = grid2
    tq = e.u32(MM + 4); tiles = {}
    for i in sorted(set(grid)):
        k = i - 1 & 0xFFFF
        tiles[k] = {'yOffset': e.u8(MM + 0x30 + 12 * k + 8) if k < 1024 else 0, 'fallback': e.u8(MM + 0x30 + 12 * k + 9) if k < 1024 else 0, 'quad': list(e.read(tq + 4 + 19 * k, 19)) if k < 1024 else [0] * 19}
    go = MM + 0x4058
    m = {'originX': e.f32(MM + 0x1A608), 'originZ': e.f32(MM + 0x1A60C), 'tsx': e.u8(g + 8), 'tsz': e.u8(g + 9), 'w': w, 'h': h, 'grid': [i - 1 & 0xFFFF for i in grid], 'tiles': tiles,
         'go': {'x': e.u8(go + 0xC), 'z': e.u8(go + 0xD)}, 'gogrid': [e.u16(go + 0x90 + 2 * i) for i in range(480)], 'collisionBufferY': 15}
    spr = GS + e.u16(ED + 0x52) * SPR; sc = e.u32(0x801584F0 + e.u16(ED + 0x50) * 0x28); t = e.u32(spr); d = {}
    for s in range(240):
        v = e.u16(sc + 2 * s); a = anim(e, t, v & 0x1FFF, (v & 0x6000) == 0x2000)
        if a: d[s] = a
    return {'map': m, 'danim': d, 'wan': drop_anim(e), 'vis': [m['tsx'], m['tsz'], m['originX'], m['originZ'], e.read(MM + 0x19E28, 42 * 38).hex()]}
