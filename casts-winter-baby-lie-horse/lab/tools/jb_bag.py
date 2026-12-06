#!/usr/bin/env python3
"""Single bags and list bookkeeping on the job board (2026-12-06). Runs on the machine itself (not in the container):
only the claim files in the coord folder are read and written (tools/coord.py; tools/hm64_coord_sync.sh carries them
to and from the branch lab-coord).

  python3 jb_bag.py claim  COORD NAME MACHINE    -> prints run | held | done   (a bag = a list of one job)
  python3 jb_bag.py done   COORD NAME MACHINE    the bag is finished
  python3 jb_bag.py drop   COORD NAME MACHINE    give the bag back (not finished)
  python3 jb_bag.py hb     COORD NAME MACHINE    a sign of life while the bag runs (claims older than 30 min without
                                                 one may be taken over)
  python3 jb_bag.py empty  COORD NAME MACHINE    a list with no jobs (e.g. a block the plan does not have): done
  python3 jb_bag.py status COORD NAME ...        one line of JSON per list (coord.list_status)
A bag is claimed like a block: the claim travels two sync rounds, the earlier claim keeps it (tie: smaller name).
"""
import json
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from coord import Coord, list_status   # noqa: E402

BAG = ["bag"]


def bag(root, name, me):
    C = Coord(root, name, me, "any", 1)
    C.set_jobs(BAG)
    return C


def main(argv):
    if len(argv) < 3:
        print(__doc__)
        return 2
    cmd, root = argv[0], argv[1]
    if cmd == "status":
        for n in argv[2:]:
            print(json.dumps(dict(list_status(root, n), name=n)))
        return 0
    name, me = argv[2], argv[3]
    if cmd == "claim":
        C = bag(root, name, me)
        mine = C._parse(C.mine)["b"].get(0, ("", 0))[0]
        if mine == "done":
            print("done")
            return 0
        if mine == "claim":                                # this machine's own claim from an earlier start
            done, held = C._state()
            print("done" if 0 in done else ("held" if 0 in held and (held[0][1], held[0][0]) < (C._parse(C.mine)["b"][0][1], me) else "run"))
            return 0
        what, b = C.next_block(set())
        print({"run": "run", "wait": "held", "end": "done"}[what])
        return 0
    if cmd == "done":
        bag(root, name, me).mark_done(0)
        return 0
    if cmd == "drop":
        C = bag(root, name, me)
        C._write(f"drop 0 {C.now():.0f}")
        return 0
    if cmd == "hb":
        bag(root, name, me).heartbeat()
        return 0
    if cmd == "empty":
        C = Coord(root, name, me, "any", 1)
        C.set_jobs([])
        st = list_status(root, name)
        if st["done"] < st["blocks"]:
            C.mark_done(0, old=True)
        return 0
    print(__doc__)
    return 2


if __name__ == "__main__":
    os.environ.setdefault("HM64_COORD_NOWAIT", "1")
    sys.exit(main(sys.argv[1:]))
