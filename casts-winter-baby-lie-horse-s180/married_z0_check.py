#!/usr/bin/env python3
"""Married-table run, pre-flight (2026-11-25). The zigzag reference route (mash 10/s START>A, U276 V52 C80 D86 B134)
from power-on on one save, twice in fresh emulators (zigzag_jobs.zz_record_job = the dog-spot lab's Z0 record).

  HM64_SRAM=<save> python3 tools/married_z0_check.py --weather 1      (1 sunny, 2 rain, 3 snow)

Always: the two cold boots must give the same record; the game must load the weather asked for with the rod in Jack's
hand; the house load must come at VI 1036, draw 499 and the farm load at VI 1448, draw 704 (every save of the lab so
far); the dog must be on the beach at the beach load; Jack must reach READY.
2026-11-28 (native saves): a save whose sha256 is in EXPECT must give exactly that record, and its house / farm DRAWS may
differ from 499 / 704 (a baby in the house draws random numbers before Jack leaves: npc.c:7527 lying under 50 / 200+,
crawling and walking always) - the VIs 1036 / 1448 must still hold. EXPECT now holds every save made by the native SaveRAM
generator (tools/savegen.py, HM64_SAVEGEN_2026-11-28.md): sandbox x86 = Thomas's M4 (his run of 2026-11-28 13:12).
Rev b (2026-11-28): + the 8 lying-high saves (baby affection 230), 56 in all.
2026-12-04 (winter kit): + the 28 winter saves (winter 16 of year 2, sunny and snow, generator rev c), recorded on
Thomas's M4; --weather 3 = snow.
When Claude's sandbox has played the same save (EXPECT, by the save's sha256): the record must equal the sandbox's.

What the sandbox found on Thomas's married no-horse saves (x86 mupen64plus 2.6.0 bundle, 2026-11-25):
- Married to Karen: from 6:00 to 7:59 she stands idle in the house at x -128 z -64 [DECOMP npc.c, KAREN married
  schedule]; the reference route is the same as on an unmarried copy of the same save, to the draw.
- The sunny married save is spring 8, the Planting Festival [DECOMP game.c setFestivalDailyBits]: festival mornings draw 8
  fewer random numbers on the farm (beach load at draw 1065 against 1073; spring 1 the same; spring 3-6 / 9 / 12, any
  weekday: 1073). The run uses the save moved to spring 9 (tools/save_redate.py): beach 1073, wake 1180, READY 1259 =
  the unmarried sunny lineup2 save (spring 4) to the draw.
- The rainy married save (spring 9) = the rainy no-horse save (spring 5) to the draw: beach 7429, wake 9382, READY 10593."""
import argparse
import hashlib
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "experiments"))
from m64h.pool import run_jobs                  # noqa: E402
from tools.common import default_rom, default_sram  # noqa: E402

# zz_record_job "got", sandbox x86 mupen64plus 2.6.0 bundle (two cold boots equal), by the save's sha256
EXPECT = {
    # Harvest Moon 64 (USA).beach-lineup2-horse-sunny-married.SaveRAM: spring 13, sunny, married to Karen, horse on the farm
    # at x 492.879 z -69.384, dog x -197.272 z 222.243 - the same record as the unmarried sunny horse save (b0f2a284)
    "0f33f322f65546b2c00e023df6538d35c149b32731b92a57cd5a8cbb9ccd5f44":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190],
         "ready": [339, -92.0, 194.0, 1269]},
    # Harvest Moon 64 (USA).beach-lineup2-horse-rainy-married.SaveRAM: spring 12, rain - the same record as the rainy
    # horse save (287c11a6) and the rainy no-horse saves (sandbox, 2026-11-27)
    "8cbe43a540e30d5bf8abfcf54356779e823921337e1c0349f5fbe681cba98716":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382],
         "ready": [339, -92.0, 194.0, 10593]},
    # Harvest Moon 64 (USA).beach-lineup2-nohorse-married-sunny.SaveRAM (01999fee..., spring 8) moved to spring 9 (Tuesday)
    # by tools/save_redate.py --day 9 --weekday 2: sunny, married to Karen, no horse, dog x -197.272 z 222.243, tile 18:23
    "237e3d1dfe5d220e28015cc865409fdcf467ed8423d258f6bde302e03fa2ab09":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1073], "wake": [213, 1180],
         "ready": [339, -92.0, 194.0, 1259]},
    # Harvest Moon 64 (USA).beach-lineup2-nohorse-married-rainy.SaveRAM: spring 9, rain, married to Karen, no horse,
    # dog x -197.272 z 222.243, tile 18:23 - the same record as the rainy no-horse save (8e972d75), to the draw
    "629912496c6211d0da630c895176336c45c57ffccf4f1451d83d932e9f34b03c":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382],
         "ready": [339, -92.0, 194.0, 10593]},
    # ---- native SaveRAM generator, 2026-11-28 (tools/savegen.py; file name = Harvest Moon 64 (USA).<name>.SaveRAM)
    # beach-lineup2-horse-married-baby-crawling-rainy-spring9-y2-native
    "18ffffecbd9d9e6181f45849f1c998757a3d1a0119d46c6ae1216d580ab06e08":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 7755], "wake": [213, 9720], "ready": [339, -92.0, 194.0, 10923]},
    # beach-lineup2-horse-married-baby-crawling-rainy-summer10-y2-native
    "2784bb68f324fc73a31c21aad49805261b18deab694bc0b17f18bf67ec89d2fe":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 7755], "wake": [213, 9720], "ready": [339, -92.0, 194.0, 10923]},
    # beach-lineup2-horse-married-baby-crawling-sunny-spring9-y2-native
    "3daa30293019de4b152759bb4b0619e8b27c4de5bec476c047541608bf610244":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1399], "wake": [213, 1506], "ready": [339, -92.0, 194.0, 1583]},
    # beach-lineup2-horse-married-baby-crawling-sunny-summer10-y2-native
    "d4b384e942b01bfaf23b3741aaf6828beccbb6a6f058c1f76d08ff5b2da8044e":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1399], "wake": [213, 1506], "ready": [339, -92.0, 194.0, 1583]},
    # beach-lineup2-horse-married-baby-lying-high-rainy-spring9-y2-native
    "9ab7158241bb25439e1c08c0c8727a5704e92ff2b6b9b7158754d483682abc5c":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-horse-married-baby-lying-high-rainy-summer10-y2-native
    "0bce06ece4b5e91f9c9d9c41058db2e190d3b0660e7001bae84d17ac2595382b":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-horse-married-baby-lying-high-sunny-spring9-y2-native
    "09bc8db79cb813658fe570943085d489cfca1b1cf3e2ba303965fcb8f2c66cc2":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1279], "wake": [213, 1386], "ready": [339, -92.0, 194.0, 1457]},
    # beach-lineup2-horse-married-baby-lying-high-sunny-summer10-y2-native
    "42b87001a2caf2557a27a23ae7e4fa2592fa0ddec71deaaddbbb6f0271468a13":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1279], "wake": [213, 1386], "ready": [339, -92.0, 194.0, 1457]},
    # beach-lineup2-horse-married-baby-lying-low-rainy-spring9-y2-native
    "3f1bc81646f8084dd7358a08636f9ca5a1bccff5bead801400f9fc67d642ba65":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 7619], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-horse-married-baby-lying-low-rainy-summer10-y2-native
    "d0ace155cae81e2422ea4fb97e0ffab69fed8ba5742174a2f9b328dd49fd6099":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 7619], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-horse-married-baby-lying-low-sunny-spring9-y2-native
    "fbb1e6ca01989ef733aa3bd63d4e813be67b0be503c774eef5853a26888e8320":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1291], "wake": [213, 1398], "ready": [339, -92.0, 194.0, 1479]},
    # beach-lineup2-horse-married-baby-lying-low-sunny-summer10-y2-native
    "5746f293306e46b09c587ea2eaae0e68f2506dcd8dfef13efd8b8a04ae9f6ed7":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1291], "wake": [213, 1398], "ready": [339, -92.0, 194.0, 1479]},
    # beach-lineup2-horse-married-baby-lying-mid-rainy-spring9-y2-native
    "d5736925b08df209d3b296ce1a6e86463cb4276fb651c91fb2a0234636dcb729":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-married-baby-lying-mid-rainy-summer10-y2-native
    "10f52782bf4d451f6fa61f433d31504a3424f4d90bd5d684b333fee0a6836c20":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-married-baby-lying-mid-sunny-spring9-y2-native
    "c2646db70e04d456c8f5c2338e2324692c476cf2c9c4ff44c41cf33dc5fa740d":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-horse-married-baby-lying-mid-sunny-summer10-y2-native
    "b45fa3e3099978dfc5a968a6f11ed837707a4d76b69e75b20f9ed6c8e1f9a49f":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-horse-married-baby-walking-rainy-spring9-y3-native
    "57f0695d8d1bc8ea6eae260bfc43b9356f3dfe25ff2cf08fe635516cfd96f675":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 7461], "wake": [213, 9436], "ready": [339, -92.0, 194.0, 10655]},
    # beach-lineup2-horse-married-baby-walking-rainy-summer10-y3-native
    "056752da83ee2973a6c646dbd51288ead0550c1e39828b84fcb08ef41784d8aa":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 7461], "wake": [213, 9436], "ready": [339, -92.0, 194.0, 10655]},
    # beach-lineup2-horse-married-baby-walking-sunny-spring9-y3-native
    "4780f2511d079105d4a4d4e3a4e108f5164caf140e05c8137331d8a27f2c2eb1":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1111], "wake": [213, 1218], "ready": [339, -92.0, 194.0, 1293]},
    # beach-lineup2-horse-married-baby-walking-sunny-summer10-y3-native
    "d4515b3d52c80539ba6818bc26f32a1aea556f60b2511bb7556a607ef448d575":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1111], "wake": [213, 1218], "ready": [339, -92.0, 194.0, 1293]},
    # beach-lineup2-horse-married-rainy-spring9-y1-native
    "0c71bed75fef416bc8ee58722562b47fdc2a955cd8155ae20fbb049c8274aa60":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-married-rainy-summer10-y1-native
    "d1a9df359abe58c5234bcaae454fcd265c47f07a3001c19cd000dd4cb027ae9c":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-married-sunny-spring9-y1-native
    "231b535ed5a901932e97070378fd7a1dd0713e41f82f4bf8aa3fbc3b5da485d3":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-horse-married-sunny-summer10-y1-native
    "f15111a5f8d262a2a978c5c756189375920c71c7ad5fd64149652f16ab3bedc7":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-horse-rainy-spring9-y1-native
    "c0d13fb62ae3d69923011c81f44ae294da3f74c610932414b3f94f1c9522975f":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-rainy-summer10-y1-native
    "9c54fd9622c819acc8a02b0e5d69632d2dc4a0427eb878d8395e3a8000d3e054":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-horse-sunny-spring9-y1-native
    "99574b2d50958a1574062c4b576fc8b7247558e9eaf3e3bd4f60d87e5496a090":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-horse-sunny-summer10-y1-native
    "f948947c99a19dd462d8feb17a362fc8cdab5569d606110aaf6a6edd22491bb2":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1083], "wake": [213, 1190], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-nohorse-married-baby-crawling-rainy-spring9-y2-native
    "725199461027cc13606bc35a1d9365d3d415e33402a42cf9c32359ed81fed730":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 7755], "wake": [213, 9720], "ready": [339, -92.0, 194.0, 10923]},
    # beach-lineup2-nohorse-married-baby-crawling-rainy-summer10-y2-native
    "5d5e656962e7fa87ba0362ee8ad609a1fb92b4d42c7e31b20966f526ba821f58":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 7755], "wake": [213, 9720], "ready": [339, -92.0, 194.0, 10923]},
    # beach-lineup2-nohorse-married-baby-crawling-sunny-spring9-y2-native
    "7b14d182530a6115dc5413ca79a8f60a85f32f59c8dee35218b858e2d6749dfa":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1395], "wake": [213, 1502], "ready": [339, -92.0, 194.0, 1575]},
    # beach-lineup2-nohorse-married-baby-crawling-sunny-summer10-y2-native
    "ae119c6ac23bb379157afa019faa8c83923fefdd136e6fe547aaeb1727f05512":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1395], "wake": [213, 1502], "ready": [339, -92.0, 194.0, 1575]},
    # beach-lineup2-nohorse-married-baby-lying-high-rainy-spring9-y2-native
    "71689c92a0de4f7c872ad82af2a244f50048381d6fca2f5d45c2113bde61a45a":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-nohorse-married-baby-lying-high-rainy-summer10-y2-native
    "88ae75fa728d2c5bc4a566156726fbcb3c27ef6823593f2a6c93301052c1369b":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-nohorse-married-baby-lying-high-sunny-spring9-y2-native
    "f62479985c6115b69df4e634b72dbd093bbdc15c235f2e76c82cb60235d41373":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1269], "wake": [213, 1376], "ready": [339, -92.0, 194.0, 1453]},
    # beach-lineup2-nohorse-married-baby-lying-high-sunny-summer10-y2-native
    "8fde075dc3b03af176bfc681fbb11b10f8eb72cda62c5d87e890b631a1903776":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1269], "wake": [213, 1376], "ready": [339, -92.0, 194.0, 1453]},
    # beach-lineup2-nohorse-married-baby-lying-low-rainy-spring9-y2-native
    "5a484f05ff969b549514fa2bac5ee00523cb55c79a115711b7284245902f50a9":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-nohorse-married-baby-lying-low-rainy-summer10-y2-native
    "f765fae7fdf48f3a85960754d261087fc213f8de6bac0b7b61755acbc143d51d":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 7601], "wake": [213, 9576], "ready": [339, -92.0, 194.0, 10789]},
    # beach-lineup2-nohorse-married-baby-lying-low-sunny-spring9-y2-native
    "bfaba607861e18bb43c6d4371ca76750d14d76ff6eeb902a10a7babdb2fd8c94":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1279], "wake": [213, 1386], "ready": [339, -92.0, 194.0, 1461]},
    # beach-lineup2-nohorse-married-baby-lying-low-sunny-summer10-y2-native
    "8ca2cc00c8bf4079dd1c5e806c7859cb5c2cabcb3710575d478033e70c5e2e0d":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1279], "wake": [213, 1386], "ready": [339, -92.0, 194.0, 1461]},
    # beach-lineup2-nohorse-married-baby-lying-mid-rainy-spring9-y2-native
    "62aad9e6a4725eebf2776f1ff2ce49dcb060db778873a883104816edb86e658c":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-married-baby-lying-mid-rainy-summer10-y2-native
    "31cb4524b29751724cbd448dc48a5fbfdfab1d469db61771abf06c9832a88f96":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-married-baby-lying-mid-sunny-spring9-y2-native
    "ce4cd8982272693e9cb893d2cd30952ccace37e6f4370d812260b5cc9a60906e":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1081], "wake": [213, 1188], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-nohorse-married-baby-lying-mid-sunny-summer10-y2-native
    "1cb3093118132de4a6c07fb2487a28d6a7d8d635183789ecb253d4d475ce835b":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1081], "wake": [213, 1188], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-nohorse-married-baby-walking-rainy-spring9-y3-native
    "288b3f5e4c6afc6fa35e8d8d1578fef825b80fa9d361b4f23c72c6262d166990":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 7461], "wake": [213, 9436], "ready": [339, -92.0, 194.0, 10655]},
    # beach-lineup2-nohorse-married-baby-walking-rainy-summer10-y3-native
    "4847d9194365f1737d038d413c2e5b9cfd92e80cb001f1eaeb1f792a0afe37e1":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 7461], "wake": [213, 9436], "ready": [339, -92.0, 194.0, 10655]},
    # beach-lineup2-nohorse-married-baby-walking-sunny-spring9-y3-native
    "0777f2c2d9d7a76a2bcdd8d144bcd20084b25c823840b0d8e740f4e275e39a79":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1107], "wake": [213, 1214], "ready": [339, -92.0, 194.0, 1287]},
    # beach-lineup2-nohorse-married-baby-walking-sunny-summer10-y3-native
    "b183aa2a22d8d0457a2799bc481aae390b4431d83b6593d71133a2eff71d2b37":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1107], "wake": [213, 1214], "ready": [339, -92.0, 194.0, 1287]},
    # beach-lineup2-nohorse-married-rainy-spring9-y1-native
    "c090299acf404db13edf2a02034972a6d8fb27a362b05d3a25f6153e0f164b51":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-married-rainy-summer10-y1-native
    "0e3e2d843c58ed6b6dfb93d25f7cc31872be84fcf246eb9d4f4ee9158335e464":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-married-sunny-spring9-y1-native
    "1465fcd314b78c6b1e9c67f9174f0744d5166025cce56498af8fe90bcba28d55":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1073], "wake": [213, 1180], "ready": [339, -92.0, 194.0, 1259]},
    # beach-lineup2-nohorse-married-sunny-summer10-y1-native
    "46e4e107d349b2fa6bd4b619e27040d984b86b872c9a016f199e3d08913c2336":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1081], "wake": [213, 1188], "ready": [339, -92.0, 194.0, 1269]},
    # beach-lineup2-nohorse-rainy-spring9-y1-native
    "8376fc445d4e6ffcdce074383b3c8b054eba26c0f6062664f2a683b578d4fc58":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-rainy-summer10-y1-native
    "3c54ef0dd0ac3f3906ed970aa41f729c8a071328fe1ef494b616210b88dba80d":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 7429], "wake": [213, 9382], "ready": [339, -92.0, 194.0, 10593]},
    # beach-lineup2-nohorse-sunny-spring9-y1-native
    "8ce7aa50274d6f543910cba8c1e34a5fc2ec59c1f6eb10fb3df74cd447f0ba4d":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1073], "wake": [213, 1180], "ready": [339, -92.0, 194.0, 1259]},
    # beach-lineup2-nohorse-sunny-summer10-y1-native
    "4278427331e7faf89ea6ee3126a25e013fdf183c3646a4b79c762ca93b065c4b":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1081], "wake": [213, 1188], "ready": [339, -92.0, 194.0, 1269]},
    # ---- native SaveRAM generator rev c, winter 16 of year 2 (2026-12-04, tools/savegen.py --set winter): made and recorded on
    # Thomas's M4 (ARM image, run 20261204-135130) from the two seeds; the sandbox's stand-in files gave the same records
    # beach-lineup2-horse-married-baby-crawling-snowy-winter16-y2-native
    "4558ec284bae78bbaad6e20006b29001d0d4be798f49e4d4836ce52f34fc81dc":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 2229], "wake": [213, 2634], "ready": [339, -92.0, 194.0, 2823]},
    # beach-lineup2-horse-married-baby-crawling-sunny-winter16-y2-native
    "46e08c005469fc9441957fdfd67d28f6c82e0a27337c616e1d1fdada139952f8":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1383], "wake": [213, 1490], "ready": [339, -92.0, 194.0, 1571]},
    # beach-lineup2-horse-married-baby-lying-high-snowy-winter16-y2-native
    "bfb252c08302ec94a999346420d4303069f3e48e23eb8e157edb5277e21e627c":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 2027], "wake": [213, 2354], "ready": [339, -92.0, 194.0, 2587]},
    # beach-lineup2-horse-married-baby-lying-high-sunny-winter16-y2-native
    "cf853660e540283d4c57c59962b202e1ce1641f23c65c71f19e08b7e48344ee0":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1261], "wake": [213, 1368], "ready": [339, -92.0, 194.0, 1439]},
    # beach-lineup2-horse-married-baby-lying-low-snowy-winter16-y2-native
    "579344821da07e9d3c3c83c0118f0270ae7ecf42c841e07f51cce3fc018da6fd":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1965], "wake": [213, 2260], "ready": [339, -92.0, 194.0, 2481]},
    # beach-lineup2-horse-married-baby-lying-low-sunny-winter16-y2-native
    "5ed5d25115c5eef903be64b394102bc3ef8c189ee599d2969edbcdee9044c036":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1269], "wake": [213, 1376], "ready": [339, -92.0, 194.0, 1451]},
    # beach-lineup2-horse-married-baby-lying-mid-snowy-winter16-y2-native
    "ae35d8898fe2ba9c5b73fef387dd07f4d71dad220c531c7a8688dccf84cc3d01":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-horse-married-baby-lying-mid-sunny-winter16-y2-native
    "bef33bbd988b2b0148c58b667907d01058c3c901728b04fdccf704cb6bd89faf":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1071], "wake": [213, 1178], "ready": [339, -92.0, 194.0, 1255]},
    # beach-lineup2-horse-married-baby-walking-snowy-winter16-y2-native
    "6a93728f2e831ec1e36b7e6cc575d5a388d8a938323b982622feb6c695d2e620":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1975], "wake": [213, 2302], "ready": [339, -92.0, 194.0, 2559]},
    # beach-lineup2-horse-married-baby-walking-sunny-winter16-y2-native
    "b5b7b46950e9b11bbbacc699e473cb49c6629040555994e2e15348d37b66e684":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1095], "wake": [213, 1202], "ready": [339, -92.0, 194.0, 1271]},
    # beach-lineup2-horse-married-snowy-winter16-y2-native
    "c3246ce1fcdc318b44eb239729125cae90a10476dba513542c2db51faf48507e":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-horse-married-sunny-winter16-y2-native
    "c2f3e35e370f3bb68939e6a2ce69d1b84f97706a4c90a170bae06e6f006061b4":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1071], "wake": [213, 1178], "ready": [339, -92.0, 194.0, 1255]},
    # beach-lineup2-horse-snowy-winter16-y2-native
    "16b463910aaa0acd2b6b5fcae0b7891607919395824c89d9760cbc2619f4518a":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-horse-sunny-winter16-y2-native
    "9c32d14c9443687021af3856b12ce0e4ff124a1074e3e9246ac657801bd9ef3c":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1071], "wake": [213, 1178], "ready": [339, -92.0, 194.0, 1255]},
    # beach-lineup2-nohorse-married-baby-crawling-snowy-winter16-y2-native
    "7d8044bbbb3d9ebfabba5b9cba8a931f2999f1832f74b848d37120bf337c3937":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 2189], "wake": [213, 2590], "ready": [339, -92.0, 194.0, 2773]},
    # beach-lineup2-nohorse-married-baby-crawling-sunny-winter16-y2-native
    "6bf3ba7265de2c74f2b2bceefc3806c438ed8f2e9c8f6eb0458342ce050c356c":
        {"house": [1036, 503], "farm": [1448, 1020], "beach": [2264, 1381], "wake": [213, 1488], "ready": [339, -92.0, 194.0, 1563]},
    # beach-lineup2-nohorse-married-baby-lying-high-snowy-winter16-y2-native
    "55994d6f189d01baeeadd889e81ce0bd0c3ce3b98f220cd2acf6dadca1cb6599":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 2027], "wake": [213, 2354], "ready": [339, -92.0, 194.0, 2587]},
    # beach-lineup2-nohorse-married-baby-lying-high-sunny-winter16-y2-native
    "97c256500bdc1d01b2fe19e50c86c151ec7a791300f2936ff66b6dba7b5c5f03":
        {"house": [1036, 501], "farm": [1448, 894], "beach": [2264, 1259], "wake": [213, 1366], "ready": [339, -92.0, 194.0, 1437]},
    # beach-lineup2-nohorse-married-baby-lying-low-snowy-winter16-y2-native
    "c2a07338f55e3a36dc295dc8bd2d42c55b639a566d4289b05a7c898ef232b51e":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 2013], "wake": [213, 2366], "ready": [339, -92.0, 194.0, 2583]},
    # beach-lineup2-nohorse-married-baby-lying-low-sunny-winter16-y2-native
    "d369d4043052ff23b53496a4fce509fc0c20a8b1d523ff888119029b5e16004f":
        {"house": [1036, 501], "farm": [1448, 898], "beach": [2264, 1263], "wake": [213, 1370], "ready": [339, -92.0, 194.0, 1439]},
    # beach-lineup2-nohorse-married-baby-lying-mid-snowy-winter16-y2-native
    "b8ca84d9a032db6a88b3c5828a7d1740c920b45beffd5b54afaa88c2607bbacf":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-nohorse-married-baby-lying-mid-sunny-winter16-y2-native
    "31064a352401fea0e400e520bc368441d45a00c075e3a3c661d5fdb536073cbf":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1065], "wake": [213, 1172], "ready": [339, -92.0, 194.0, 1247]},
    # beach-lineup2-nohorse-married-baby-walking-snowy-winter16-y2-native
    "391368a199056fe839cfc69bf7b11cf01b8a573605395ad4290bb790492b45f8":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1937], "wake": [213, 2284], "ready": [339, -92.0, 194.0, 2501]},
    # beach-lineup2-nohorse-married-baby-walking-sunny-winter16-y2-native
    "5e102ce781b1516a94d54fba4d8afbef3a3759eafd04ccb6e48ed3b7692cda6d":
        {"house": [1036, 501], "farm": [1448, 728], "beach": [2264, 1093], "wake": [213, 1200], "ready": [339, -92.0, 194.0, 1275]},
    # beach-lineup2-nohorse-married-snowy-winter16-y2-native
    "7de8ef53781d004cd0d9d7a5283f854bd758847b33caf593dcf12c662c9820b5":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-nohorse-married-sunny-winter16-y2-native
    "800895332d1c9bbb4b48b204d891280e492111724a10534d91a209ca78c7bcd5":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1065], "wake": [213, 1172], "ready": [339, -92.0, 194.0, 1247]},
    # beach-lineup2-nohorse-snowy-winter16-y2-native
    "42950ae0c7267bb600a282a2f90b13a765f636460821d661942ca89c89abbe0f":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1903], "wake": [213, 2236], "ready": [339, -92.0, 194.0, 2465]},
    # beach-lineup2-nohorse-sunny-winter16-y2-native
    "a58534f66466347a7faf6228c892b015e674376d89522e17032b180f1f3c1e49":
        {"house": [1036, 499], "farm": [1448, 704], "beach": [2264, 1065], "wake": [213, 1172], "ready": [339, -92.0, 194.0, 1247]},
}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--weather", type=int, required=True, help="gWeather the save must load (weather.h: 1 sunny, 2 rain, 3 snow)")
    a = ap.parse_args()
    sram = default_sram()
    if not sram or not Path(sram).is_file():
        print(f"STOP: no save (HM64_SRAM={os.environ.get('HM64_SRAM')})", flush=True)
        return 2
    sha = hashlib.sha256(Path(sram).read_bytes()).hexdigest()
    import zigzag_jobs as ZJ
    res = list(run_jobs(ZJ.zz_record_job, [{"run": 1}, {"run": 2}], rom=default_rom(), sram=sram, workers=2, fresh=True))
    bad = [r for r in res if "_error" in r]
    if bad:
        print("STOP: the record run failed: " + bad[0]["_error"][-600:], flush=True)
        return 2
    res.sort(key=lambda r: r["_job"]["run"])
    x, y = ({k: v for k, v in r.items() if k != "_job"} for r in res)
    got = x["got"]
    sv = x["info"].get("save", {})
    d5 = x["info"]["stages"].get("5", {}).get("dog", {})
    print(f"  save {sha[:12]}: {sv.get('season_name')} {sv.get('day')} year {sv.get('year')}, weather {sv.get('weather')}, "
          f"rod in hand {sv.get('rod_in_hand')}; dog at the beach load: {d5.get('map')} x {d5.get('x')} z {d5.get('z')}", flush=True)
    print(f"  reference route: {json.dumps(got)}", flush=True)
    stops = []
    if x != y:
        stops.append("two cold boots of this save gave different records (not repeatable)")
    if sv.get("weather") != a.weather:
        stops.append(f"the game loads weather {sv.get('weather')}, not {a.weather}")
    if not sv.get("rod_in_hand"):
        stops.append("the rod is not in Jack's hand at the house load")
    want = EXPECT.get(sha)
    if (got.get("house") or [None])[0] != 1036 or (got.get("farm") or [None])[0] != 1448:
        stops.append(f"house / farm loads at VI {got.get('house')} / {got.get('farm')}, not VI 1036 / 1448 as on every lab save")
    elif want is None and (got.get("house") != [1036, 499] or got.get("farm") != [1448, 704]):
        stops.append(f"house / farm loads {got.get('house')} / {got.get('farm')}, not [1036, 499] / [1448, 704] as on every lab save "
                     "(a save with other draws there - e.g. a baby in the house - needs its record in EXPECT)")
    if d5.get("map") != "beach":
        stops.append(f"the dog is not on the beach at the beach load ({d5.get('map')})")
    if not got.get("ready"):
        stops.append("Jack did not reach READY on the reference route")
    if want is not None and got != want:
        stops.append(f"the reference route does not give Claude's sandbox numbers {json.dumps(want)} - this emulator build "
                     "differs from the sandbox on this save")
    if stops:
        for s in stops:
            print("STOP: " + s, flush=True)
        print("Nothing was run. Send this log to Claude.", flush=True)
        return 3
    if want is not None:
        print("  equal to Claude's sandbox record of this save (x86 build): OK", flush=True)
    else:
        print("  no sandbox record of this save yet: the structural checks passed (repeatable, weather, rod, house / farm "
              "loads, dog on the beach, READY) - send this line to Claude with the results", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
