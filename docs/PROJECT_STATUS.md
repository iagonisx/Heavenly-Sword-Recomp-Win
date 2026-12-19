# Heavenly Sword Recompilation — Project Status (Windows x64 Port)

Last updated: 2026-12-19

## Target Binary
- **Title:** Heavenly Sword (`BCUS98132`, v01.00, Disc)
- **Decrypted ELF:** `18,377,288` bytes (`PT_LOAD` x4: `0x00010000`, `0x00E80000`, `0x10000000`, `0x10130000`)
- **WWS Policy Module Fingerprint:** `0x231CD5AA1CB29C4D` (`0x1009A900`, `11,136` bytes) — **VERIFIED MATCH**
- **Upstream Fork:** Forked from [erikomis/heavenly-sword-recomp](https://github.com/erikomis/heavenly-sword-recomp) (`ps3recomp` v0.20.0) — Windows x64 Vulkan port (work in progress, AI-accelerated development, target: locked 60 FPS).
- **Test Hardware:** AMD Ryzen 5 5600X + AMD Radeon RX 6750 XT (Windows 11 x64, Vulkan 1.4).

## Subsystem Status

| Subsystem | Status | Verified Evidence |
|---|---|---|
| Disc EBOOT Decryption (`BCUS98132`) | **IMPLEMENTED** | `EBOOT.elf` (`18,377,288` bytes), valid PPC64 ELF magic `7F454C4602020166`, WWS PM FNV-1a exact match. |
| PPU Static Recompilation (6 TOCs + Jump Tables) | **IMPLEMENTED** | `53,470` PPU functions lifted across `12` chunks via patched `ps3recomp` (`d81c393e`), optimized with `tools/lift_opt.py` (`cr,drain,nan,noalias,so,tail` + `[[clang::musttail]]` + `__restrict`), compiled with `-O3 -mavx2 -mfma`, `4,888` TOC-switch stubs, `6` jump-table dispatchers, `165` HLE imports across `13` PS3 libraries, `hs_aspect_hook` applied. |
| Windows Graphics Settings Menu (`F2`) & Post-FX | **IMPLEMENTED** | Native WinForms dark-themed menu (`tools/hs_settings.ps1`, `Configurar Graficos (Heavenly Sword).cmd`, and live in-game `F2` hotkey): internal resolution `720p / 1080p / 1440p / 4K` (`PS3_RES_SCALE`), live hot-reloading **SMAA 1x** (`PS3_AA=smaa`), **AMD FidelityFX CAS / FSR RCAS** (`PS3_SHARPEN`), **Vibrance**, **Contrast**, live **30 FPS VBlank-synced lock** (`PS3_FPS_CAP=30`, `29.9 FPS`, `p50 33.4 ms`, `p95 33.8 ms`, 100% real-time speed for AFMF 2 / Frame Gen), Window/Borderless/Fullscreen, Aspect Ratio (`16:9`, `21:9`, `auto`), and title-bar FPS toggle. Verified `[RSX vulkan] picture: AA SMAA, sharpen 0.40` running with `rsx_present_thread` at `0.04 ms` overhead. |
| Embedded SPU ELFs (Havok Collide, FMOD Ex, Havok Integrate) | **IMPLEMENTED** | `3` SPU ELFs extracted and lifted: `spu_0000` (`1,680` funcs, `slot_rereq` patch applied), `spu_0001` (FMOD Ex, `1,682` funcs), `spu_0002` (`902` funcs) + `spu_workloads.c`, compiled with `-O2 -mavx2 -mfma`. |
| WWS Job Manager Policy Module (`0x1009A900`) | **IMPLEMENTED** | `187` SPU functions lifted (`hs_job_pm`, LS `0xA00`), registered under FNV-1a `0x231CD5AA1CB29C4D` via `pm_register.c`, resolved at runtime (`image=980001`) on 5 SPUs. |
| WWS Job Modules (`0xC0DEC0DE`) | **IMPLEMENTED** | All `12` WWS job modules extracted and lifted with `--promote-regs` (`4,399` SPU functions total, **`0` unsupported instructions**) + `jobmods_register.c`, compiled with `-O2 -mavx2 -mfma`. |
| x86-64 `SPU_FLOAT_RZ=1` SIMD Fast Path | **IMPLEMENTED** | Implemented MXCSR RZ+FTZ+DAZ (`0xFFC0`) mode in `spu_channels.c` and native 4-wide SSE/FMA `spu__x8_rz_fa/fm/fma` + `SPU__DP_RN*` guards in `spu_helpers.h`. Eliminated double-widening overhead on Havok & WWS SPU jobs. |
| Native Windows x64 Vulkan Build (`Clang 19.1.5` + `Ninja`) | **IMPLEMENTED** | `work/build_win/HeavenlySwordRecomp.exe` built with `-O3 -mavx2 -mfma` on `ps3recomp_runtime`, `-DPS3RECOMP_RSX_VULKAN=ON`, LunarG Vulkan SDK 1.4.370.0 (`glslang` + `SPIRV-Tools-opt`), WASAPI audio, and XInput (`XInput1_4.dll`). |
| Windows Vulkan Async Batching + Deferred Destroy + Present Thread | **IMPLEMENTED** | Win32 `rsx_present_thread.h` (`SRWLOCK` + `CONDITION_VARIABLE` + `CreateThread`), `VK_DRAW_BATCH=1` (up to `6144` draws/submission), `VK_DRAW_BATCH_ASYNC=1` with `VK_DESC_CACHE` (`8192` sets, keyed by UBO), deferred `vk_vb_drain` and `vk_dq_drain`, failed pipeline variant caching (`variant_failed`), `32768`-slot vertex cache, dirty-range VS constants, and FIFO `M_VP_UPLOAD_CONST` burst path. |
| Gameplay Verification (Manual + Automated `PAD_SCRIPT`) | **IMPLEMENTED** | Tested on **AMD Ryzen 5 5600X + AMD Radeon RX 6750 XT** (Windows 11 x64, Vulkan): **45–56 FPS in-game** during normal play, **60 FPS** in logos, **30 FPS** in menus/cutscenes, and **21–29 FPS** in the heaviest ~4,800-draw Prologue crowd battle (`present max 1.1–2.0 ms`, zero crashes). Goal: locked 60 FPS. |
| Havok SPU Anti-Freeze (`slot_rereq`) | **IMPLEMENTED** | `tools/spu_patches.py` applied cleanly to `spu_0000_at_00FB6900` calling `spurs_port_request_lost` from patched `cellSpurs.c`. |
| FMOD Ex Audio on Windows (WASAPI) | **PARTIALLY IMPLEMENTED** | `spu_0001` lifted and linked; boots and initializes `cellAudio` + FMOD mixer thread cleanly. |
| XInput Controller (`XInput1_4.dll`) | **IMPLEMENTED** | `cellPad` loads `XInput1_4.dll`, polls port 0, and loads `port/input.toml` (32 bindings). Removed Win32 `VK_ESCAPE` instant-close so Start/Escape skips cutscenes properly. |

## Build Environment (Windows x64)
- **Compiler:** Visual Studio 2022 Build Tools (17.14) + LLVM Clang `19.1.5` (`clang.exe` / `clang++.exe`)
- **Build System:** CMake `4.4.4` + Ninja `1.13.2`
- **Graphics/Shaders:** LunarG Vulkan SDK `1.4.370.0` (`vulkan-1.dll`, `glslang.lib`, `SPIRV.lib`, `SPIRV-Tools-opt.lib`)
- **Port CMake Additions (`port/CMakeLists.txt`):**
  - Automatic LunarG Vulkan SDK `glslang::glslang` / `glslang::SPIRV` / `SPIRV-Tools-opt` imported-target resolution on Windows.
  - `-O3 -mavx2 -mfma` for `ps3recomp_runtime` and `-O2 -mavx2 -mfma` for `SPU_SOURCES` on x86-64.
  - 64 MB Windows main-thread stack reservation (`/STACK:67108864`).
- **Port Runner Additions (`port/main.cpp`, `port/aspect.cpp`, `port/stubs.cpp`):**
  - `#ifdef _WIN32` selection of `rsx_vulkan_backend_*` when `PS3RECOMP_RSX_VULKAN` is defined.
  - Live `PS3_FPS_CAP=30` 2-VBlank frame pacer (`33.366 ms`, hot-reloaded from `win_settings.ini`) keeping RSX FIFO draining ahead of flip for rock-solid `29.9–30.0 FPS` (`p50 33.4 ms`, `p95 33.8 ms`) and 100% real-time physics speed.
  - Sub-millisecond Win32 `frame_clock_wait` (`SwitchToThread` + `QueryPerformanceCounter` when `PS3_FRAMECLOCK_US < 1000`), avoiding 1–2 ms kernel sleep stalls on per-pass RSX fences.
  - Windows performance defaults (`VK_DRAW_BATCH=1`, `VK_DRAW_BATCH_ASYNC=1`, `GCM_ENGINE_RUNS=1`, `SPU_FLOAT_RZ=1`, `PS3RECOMP_VK_DIRECT_PRESENT=1`, `PS3RECOMP_VK_GUEST_PROGRAMS=1`, `PS3_VERBOSE=0`, `PS3_FRAMECLOCK_US=100`).
  - Live Win32 title-bar FPS counter (`PS3_TITLE_FPS=0` to disable) and `dbghelp` crash handler (`%TEMP%\heavenly_sword_crash.log`).

## Next Recommended Engineering Tasks
1. Apply `tools/lift_opt.py` (`drain,so,cr,noalias,nan,tail`) and optional PGO on Windows to further reduce lifted PPU main-thread time in the heaviest 100-soldier crowd scenes.
2. Add an optional Windows ImGui/overlay settings menu if desired.
