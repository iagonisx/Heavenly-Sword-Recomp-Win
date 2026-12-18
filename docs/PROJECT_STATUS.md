# Heavenly Sword Recompilation — Project Status (Windows x64 Port)

Last updated: 2026-12-18

## Target Binary
- **Title:** Heavenly Sword (`BCUS98132`, v01.00, Disc)
- **Decrypted ELF:** `18,377,288` bytes (`PT_LOAD` x4: `0x00010000`, `0x00E80000`, `0x10000000`, `0x10130000`)
- **WWS Policy Module Fingerprint:** `0x231CD5AA1CB29C4D` (`0x1009A900`, `11,136` bytes) — **VERIFIED MATCH**
- **Upstream Base:** `erikomis/heavenly-sword-recomp` (macOS/arm64 Metal, `ps3recomp`) — preserved untouched.

## Subsystem Status

| Subsystem | Status | Verified Evidence |
|---|---|---|
| Disc EBOOT Decryption (`BCUS98132`) | **IMPLEMENTED** | `EBOOT.elf` (`18,377,288` bytes), valid PPC64 ELF magic `7F454C4602020166`, WWS PM FNV-1a exact match. |
| PPU Static Recompilation (6 TOCs + Jump Tables) | **IMPLEMENTED** | `53,794` PPU functions lifted across `31` chunks (`ppu_recomp_000..030.cpp`), `4,888` TOC-switch stubs, `800` jump-table dispatchers, `165` HLE imports across `13` PS3 libraries. |
| Embedded SPU ELFs (Havok Collide, FMOD Ex, Havok Integrate) | **IMPLEMENTED** | `3` SPU ELFs extracted (`385,852` bytes total) and lifted: `spu_0000` (`1,680` funcs), `spu_0001` (FMOD Ex), `spu_0002` (`902` funcs) + `spu_workloads.c`. |
| WWS Job Manager Policy Module (`0x1009A900`) | **IMPLEMENTED** | `187` SPU functions lifted (`hs_job_pm`, LS `0xA00`, `--return-entries`, `--extra-funcs 0xA2C`), registered under FNV-1a `0x231CD5AA1CB29C4D` via `pm_register.c` included in `spu_workloads.c`. |
| WWS Job Modules (`0xC0DEC0DE`) | **IMPLEMENTED** | All `12` job modules extracted and lifted (`5,720` SPU functions total, `image ids 200..211`, `13` unsupported `.word`/data instructions across 2 modules). |
| Windows x64 Native Module Build (`clang` + `lld`) | **IMPLEMENTED** | `54/54` translation units compiled (`x86-64-v3`) and linked into `work/port/build/Infamous2Game.dll` (`139.7 MB`) in `3m43s` with `0` errors. |
| Windows Vulkan Boot & RSX Pipeline | **PARTIALLY IMPLEMENTED** | Window `'Heavenly Sword'` opens via Vulkan (`1280x720`), `FIOS 1.1b3` initializes, `cellSpurs` adds WWS PM (`wid=0`), reads `global.wad`, compiles guest Vulkan pipelines, renders `600` frames in `10s` with `PS3_RSX_SPLIT=0` + `GCM_FLIP_IMMEDIATE=1`. Full menu/prologue/chapter 1 gameplay not yet interactively verified on Windows. |
| Havok SPU Anti-Freeze (`slot_rereq` x86-64 port) | **RESEARCHED** | Upstream macOS fix in `tools/spu_patches.py` uses ARM64 `cntvct_el0` or `spurs_port_request_lost`; needs x86-64 Windows port (`ps3_ms_now()`). |
| FMOD Ex Audio on Windows (WASAPI) | **UNVERIFIED** | `spu_0001` lifted and linked; live audio playback past boot logos needs interactive verification. |
| Full Toolkit Patch Parity (`ps3recomp-d81c393e-hs.patch`) | **PARTIALLY IMPLEMENTED** | Currently using prebuilt Windows Vulkan `ps3recomp` engine (`PS3_MODULE_ABI 3`). Full native `HeavenlySwordRecomp.exe` CMake build on Windows requires MSVC/Clang + CMake + Vulkan SDK to apply all `cellGcmSys.c` / `spurs_job.c` patches directly. |

## Known Issues & Unsupported Instructions
- **Black screen after reading `global.wad` (current prebuilt engine limitation):**
  - The game initializes `FIOS 1.1b3`, `cellSpurs` (`wid=0`, WWS PM `0x1009A900`), reads `game.config`, `territory.config`, and `192,759` bytes of `global.wad`, compiles 2 Vulkan pipelines, and then blocks in PPU wait loop `0x00B3A648` (`timer_usleep(30 us)`) while `"Job Manager Event Handler"` (`tid=8`) waits on `event_queue_receive(q=1)`.
  - **Root cause:** The prebuilt Windows `Infamous2Recomp.exe` engine lacks the Heavenly Sword-specific `cellSpurs.c` (489 lines: `cellSpursAddWorkload`, `cellSpursReadyCountStore`, `jc_execute`, `_cellSpursLFQueueInitialize`, `spurs_port_request_lost`) and `cellGcmSys.c` (263 lines) patches from `patches/ps3recomp-d81c393e-hs.patch`.
  - **Fix path:** Build a dedicated native `HeavenlySwordRecomp.exe` on Windows from `sp00nznet/ps3recomp` (`d81c393e`) with `patches/ps3recomp-d81c393e-hs.patch` applied (requires CMake, Ninja, Windows C++ SDK/Clang, and Vulkan SDK).
- **SPU unsupported instructions (data words in `.text`):**
  - `spu_0000_at_00FB6900`: `79` `.word` (embedded data/padding in `.text`).
  - `spu_0002_at_01147C00`: `42` `.word`.
  - `jobmod_043ba61c7688_e8bd8`: `10` unsupported instructions.
  - `jobmod_5aba0227bfe5_e40`: `3` unsupported instructions.

## Next Recommended Engineering Tasks
1. Run an interactive playtest via `Play Heavenly Sword.cmd` through the logos, 1.6 GB HDD install screen, title menu, and Prologue, and inspect `work/play/<session>/stdout.log` and `stderr.log`.
2. Port `tools/spu_patches.py` (`slot_rereq` for `spu_0000_at_00FB6900`) to x86-64 using `ps3_ms_now()` so Chapter 1 fort battles do not deadlock.
3. Verify FMOD Ex SPU audio output (`spu_0001`) and controller mapping (`port/input.toml`) on Windows XInput/DualSense.
