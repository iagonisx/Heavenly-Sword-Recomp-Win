# Heavenly Sword — SPU Recompilation Inventory (`BCUS98132`)

All SPU binaries were extracted from the decrypted `BCUS98132 v01.00` `EBOOT.elf` (`18,377,288` bytes) and statically translated to C via `ps3recomp` (`spu_lifter.py`).

## 1. Embedded SPU ELFs (`extract_spu_images.py` + `spu_workloads.c`)

| Image | EBOOT Offset | Size | Role | Lifted Functions | Coverage | Unsupported |
|---|---:|---:|---|---:|---:|---|
| `spu_0000_at_00FB6900` | `0x00FB6900` | `147,348 B` | Havok Physics Collide (`hkspurs`) | `1,680` | `97.9%` | `79` `.word` (data) |
| `spu_0001_at_01048980` | `0x01048980` | `147,596 B` | FMOD Ex SPU Audio Mixer (`fmodex_spu.elf`) | Lifted (plain) | — | — |
| `spu_0002_at_01147C00` | `0x01147C00` | `90,908 B` | Havok Physics Integrate (`hkspursintegrate`) | `902` | `96.9%` | `42` `.word` (data) |

## 2. WWS Job Manager Policy Module (`tools/lift_pm.py` + `pm_register.c`)

- **Guest VA:** `0x1009A900` (`11,136` bytes, loaded at LS `0x0A00`)
- **FNV-1a Fingerprint:** `0x231CD5AA1CB29C4D`
- **Image ID:** `980001`
- **Lifted Functions:** `187` (`69` return entries, extra interrupt vector entry `0x0A2C`)
- **Integration on Windows:** `#include "pm_register.c"` appended to `work/port/spu/spu_workloads.c` so `build_module.py` registers it in the module constructor.

## 3. WWS Job Modules (`0xC0DEC0DE` headers, `jobmods_register.c`, IDs `200..211`)

| Module | File Offset | Entry (LS) | Size | Functions | Unsupported |
|---|---:|---:|---:|---:|---:|
| `jobmod_5aba0227bfe5_e40` | `0x0FA5600` | `0x04040` | `70,320 B` | `716` | `3` |
| `jobmod_827c798400f4_eea78` | `0x0FDD780` | `0x12A78` | `60,976 B` | `1,082` | `0` |
| `jobmod_043ba61c7688_e8bd8` | `0x0FEC600` | `0x0CBD8` | `36,640 B` | `323` | `10` |
| `jobmod_984e4280be49_e6840` | `0x0FF5580` | `0x0A840` | `27,184 B` | `244` | `0` |
| `jobmod_2667b694fc15_e8068` | `0x0FFC000` | `0x0C068` | `119,360 B` | `1,046` | `0` |
| `jobmod_fc471b4be5d0_e25b0` | `0x1019280` | `0x065B0` | `10,416 B` | `213` | `0` |
| `jobmod_1f517ba10f43_e3578` | `0x101BB80` | `0x07578` | `14,272 B` | `258` | `0` |
| `jobmod_0ac3bbea81e7_e17e0` | `0x101F380` | `0x057E0` | `6,576 B` | `126` | `0` |
| `jobmod_29ea1fbc6a9b_e48e0` | `0x1020D80` | `0x088E0` | `19,248 B` | `209` | `0` |
| `jobmod_fced9970dab1_e7fd8` | `0x1025900` | `0x0BFD8` | `119,232 B` | `1,036` | `0` |
| `jobmod_433ec5cecea5_e1ad0` | `0x1042B00` | `0x05AD0` | `7,360 B` | `172` | `0` |
| `jobmod_b25c3b536da1_e21b8` | `0x1044800` | `0x061B8` | `16,704 B` | `295` | `0` |

**Total WWS Job Module functions:** `5,720` (`13` unsupported instructions total).
