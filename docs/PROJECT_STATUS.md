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
| PPU Static Recompilation (6 TOCs + Jump Tables) | **IMPLEMENTED** | `53,470` PPU functions lifted across `12` chunks via patched `ps3recomp` (`d81c393e`), `4,888` TOC-switch stubs, `6` jump-table dispatchers, `165` HLE imports across `13` PS3 libraries, `hs_aspect_hook` applied. |
| Embedded SPU ELFs (Havok Collide, FMOD Ex, Havok Integrate) | **IMPLEMENTED** | `3` SPU ELFs extracted and lifted: `spu_0000` (`1,680` funcs, `slot_rereq` patch applied), `spu_0001` (FMOD Ex, `1,682` funcs), `spu_0002` (`902` funcs) + `spu_workloads.c`. |
| WWS Job Manager Policy Module (`0x1009A900`) | **IMPLEMENTED** | `187` SPU functions lifted (`hs_job_pm`, LS `0xA00`), registered under FNV-1a `0x231CD5AA1CB29C4D` via `pm_register.c`, resolved at runtime (`image=980001`) on 5 SPUs. |
| WWS Job Modules (`0xC0DEC0DE`) | **IMPLEMENTED** | All `12` WWS job modules extracted and lifted (`4,399` SPU functions total, **`0` unsupported instructions**) + `jobmods_register.c`. |
| Full Toolkit Patch Parity (`ps3recomp-d81c393e-hs.patch`) | **IMPLEMENTED** | Built natively from `sp00nznet/ps3recomp` (`d81c393e`) with `patches/ps3recomp-d81c393e-hs.patch` applied cleanly + Win32 Vulkan shims (`SRWLOCK`/`QueryPerformanceCounter` in `rsx_draw_engine.c` and `rsx_vulkan_backend.c`). |
| Native Windows x64 Vulkan Build (`Clang 19.1.5` + `Ninja`) | **IMPLEMENTED** | Compiled and linked `work/build_win/HeavenlySwordRecomp.exe` (`226 MB`) with `-DPS3RECOMP_RSX_VULKAN=ON`, LunarG Vulkan SDK 1.4.370.0 (`glslang` + `SPIRV-Tools-opt`), WASAPI audio, and XInput (`XInput1_4.dll`). |
| Windows Vulkan Boot & Guest Shaders (`glslang` HLSL→SPIR-V) | **PARTIALLY IMPLEMENTED** | Verified native boot on AMD Radeon RX 6750 XT: Win32 Vulkan swapchain `1280x720`, `guest programs: on (HLSL -> SPIR-V through glslang)`, WWS PM `wid=0` resolved (`0x231CD5AA1CB29C4D`), streamed past the old `192,759`-byte `global.wad` deadlock (`395,017+` bytes), compiled guest RSX pipelines (`-> ok`), allocated `256 MB` Vulkan vertex cache. Interactive playtest through HDD install, menu, Prologue, and Chapter 1 is the next step. |
| Havok SPU Anti-Freeze (`slot_rereq`) | **IMPLEMENTED** | `tools/spu_patches.py` applied cleanly to `spu_0000_at_00FB6900` calling `spurs_port_request_lost` from patched `cellSpurs.c`. |
| FMOD Ex Audio on Windows (WASAPI) | **UNVERIFIED** | `spu_0001` lifted and linked; live audio playback past boot logos needs interactive verification. |
| XInput Controller (`XInput1_4.dll`) | **PARTIALLY IMPLEMENTED** | `cellPad` loads `XInput1_4.dll` and begins polling port 0; button mapping verification in-game pending interactive playtest. |

## Build Environment (Windows x64)
- **Compiler:** Visual Studio 2022 Build Tools (17.14) + LLVM Clang `19.1.5` (`clang.exe` / `clang++.exe`)
- **Build System:** CMake `4.4.4` + Ninja `1.13.2`
- **Graphics/Shaders:** LunarG Vulkan SDK `1.4.370.0` (`vulkan-1.dll`, `glslang.lib`, `SPIRV.lib`, `SPIRV-Tools-opt.lib`)
- **Port CMake Additions (`port/CMakeLists.txt`):**
  - Automatic LunarG Vulkan SDK `glslang::glslang` / `glslang::SPIRV` / `SPIRV-Tools-opt` imported-target resolution on Windows.
  - 64 MB Windows main-thread stack reservation (`/STACK:67108864`).
- **Port Runner Additions (`port/main.cpp`, `port/aspect.cpp`, `port/stubs.cpp`):**
  - `#ifdef _WIN32` selection of `rsx_vulkan_backend_*` when `PS3RECOMP_RSX_VULKAN` is defined (macOS Metal and Android Vulkan untouched).
  - Win32 `QueryPerformanceCounter`, `std::mutex`/`std::condition_variable` doorbell, and `_putenv_s` `setenv`/`unsetenv`.
  - `extern "C" uint8_t* vm_base` linkage fix in `port/aspect.cpp` and Win32 `cellAudio_host_volume` / `cellPad_host_controller_kind` in `port/stubs.cpp`.

## Known Notes
- **`PS3RECOMP_RSX_PRESENT_THREAD=1` on Windows:** Ported `rsx_present_thread.h` to Win32 `SRWLOCK` + `CONDITION_VARIABLE` + `CreateThread`; verified active (`3 staging slots`, `stage_ms avg=0.052 ms`, `present max=0.8 ms`, `59.9 FPS` pacing).
- **Vulkan Draw Batching:** `VK_DRAW_BATCH=1` (up to `512` draws per submission) + `PS3RECOMP_VK_PIPELINE_CACHE` enabled by default on Windows Vulkan.
- **Live FPS Title Bar:** Win32 window title displays live `FPS` and frametime (`ms`), disable with `PS3_TITLE_FPS=0`.
- **Unbuffered stdout on mechanical HDDs:** Redirecting `stdout` to a file on a spinning HDD with `_IONBF` slows startup prints; `tools/play_win.ps1` launches directly in the console.

## Next Recommended Engineering Tasks
1. Run an interactive playtest via `Play Heavenly Sword.cmd` through the logos, 1.6 GB HDD install screen, title menu, Prologue, and Chapter 1 fort battle.
2. Verify FMOD Ex SPU audio output (WASAPI) and XInput controller responsiveness (`port/input.toml`).
3. Port `rsx_present_thread.h` to Win32 threads if Chapter 1 frame pacing benefits from async presentation.
