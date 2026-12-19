# Heavenly Sword — Static Recompilation for Windows x64 (Vulkan)

🌐 **English** · [Português (BR)](README.pt-BR.md)

A native **Windows x64 (Vulkan)** port of **Heavenly Sword** (PS3, disc `BCUS98132`, v01.00), built via static recompilation: the original PowerPC PPU and Cell SPU code is translated to C/C++ and compiled into a native x86-64 executable with Vulkan rendering. **It is not an emulator.**

> [!NOTE]
> **Fork & Attribution:** This repository is a **Windows x64 Vulkan fork** of [erikomis/heavenly-sword-recomp](https://github.com/erikomis/heavenly-sword-recomp), built on top of [ps3recomp](https://github.com/sp00nznet/ps3recomp) v0.20.0.
>
> **Work in Progress & AI-Accelerated Development:** This port is actively in development — the primary goal is to reach **locked native 60 FPS** across the entire game. Development and optimization of this Windows x64 port are **accelerated by AI**.

> **Legal Notice:** This repository contains **no game data, no firmware, no Sony keys, and no translated game code**. You must supply your own legitimate copy of Heavenly Sword (`BCUS98132`) to build locally. Fan project, not affiliated with Sony Interactive Entertainment or Ninja Theory.

---

## Current Performance & Tested Hardware

Tested on **Windows 11 x64**:
- **CPU:** AMD Ryzen 5 5600X (6C/12T, AVX2 + FMA)
- **GPU:** AMD Radeon RX 6750 XT (Vulkan 1.4)

| Scenario | Current Performance | Notes |
| --- | --- | --- |
| Boot / Logos | **60 FPS** | Locked (`~16.6 ms`) |
| Main Menu & Cutscenes | **30 FPS** | Game's native cutscene/menu cap (`~33.0 ms`) |
| In-Game Gameplay | **45 – 56 FPS** | Playable and stable; working toward **locked 60 FPS** |
| Heavy Crowd Battles (~4,800 draws/f) | **21 – 29 FPS** | Ongoing CPU/RSX single-thread optimization target |

---

## Features (Windows x64 Vulkan Release)

- **Full PPU + SPU Static Recompilation:**
  - `53,470` PPU functions lifted, optimized with `tools/lift_opt.py` (`cr,drain,nan,noalias,so,tail`, `[[clang::musttail]]`, `__restrict`), compiled with Clang 19.1.5 `-O3 -mavx2 -mfma`.
  - Embedded SPU ELFs (Havok Collide + `slot_rereq` anti-freeze patch, FMOD Ex SPU Mixer, Havok Integrate), WWS Job Manager Policy Module (`0x231CD5AA1CB29C4D`), and all `12` WWS Job Modules (`4,399` SPU functions, `0` unsupported instructions).
  - Native x86-64 `SPU_FLOAT_RZ=1` SIMD fast path (MXCSR RZ+FTZ+DAZ with 4-wide SSE/FMA).
- **Native Vulkan Backend & Async Pipeline:**
  - Guest PS3 shaders compiled to SPIR-V via LunarG Vulkan SDK (`glslang` + `SPIRV-Tools-opt`) with persistent SPIR-V and Vulkan pipeline caching.
  - Win32 async presentation thread (`rsx_present_thread.h`), dual-slot async draw batching (`VK_DRAW_BATCH_ASYNC=1`), descriptor set caching (`VK_DESC_CACHE`), deferred vertex-buffer and image/framebuffer destruction, and sub-millisecond Win32 `frame_clock_wait`.
- **In-Game Graphics Settings Menu (`F2`):**
  - Open anytime inside the game with **`F2`** or before launching via [`Configurar Graficos (Heavenly Sword).cmd`](Configurar%20Graficos%20%28Heavenly%20Sword%29.cmd):
    - **Internal Resolution:** `720p (1x)`, `1080p (1.5x)`, `1440p (2x)`, `4K / 2160p (3x)`
    - **Anti-Aliasing:** **SMAA 1x (High)** — live hot-reload in-game
    - **Sharpening:** **AMD FidelityFX CAS** (FSR RCAS stage, `0%–100%`) — live hot-reload in-game
    - **Vibrance & Contrast** — live hot-reload in-game
    - **Display Mode:** Windowed, Borderless, Fullscreen (`F11` / `Alt+Enter`), Aspect Ratio (`16:9`, `21:9`, `Auto`), Title-Bar FPS counter
    - **FPS Cap (`PS3_FPS_CAP`):** Live toggle between **Unlocked** (`45–56 FPS`) and **Locked 30 FPS (2-VBlank Sync)** for 100% real-time PS3 speed with zero slow-motion — ideal for doubling to 60 FPS with **AMD Fluid Motion Frames (AFMF 2)** or Lossless Scaling.
- **Input & Audio:**
  - Native **XInput** (`XInput1_4.dll`) + keyboard/mouse remappable via [`port/input.toml`](port/input.toml).
  - **WASAPI** audio output with elastic audio pacing (`AUDIO_ELASTIC=1`).

---

## Launching (Windows x64)

1. Place your decrypted `EBOOT.elf` and disc files (`PS3_GAME/`) in `work/` and compile `work\build_win\HeavenlySwordRecomp.exe` (VS 2022 LLVM Clang 19+, CMake, Ninja, LunarG Vulkan SDK).
2. Double-click [`Play Heavenly Sword.cmd`](Play%20Heavenly%20Sword.cmd) (or run `powershell -File tools\play_win.ps1`).
3. Press **`F2`** in-game to open the Graphics Settings menu, or **`F11` / `Alt+Enter`** for fullscreen.

---

## Project Status & Roadmap

See [`docs/PROJECT_STATUS.md`](docs/PROJECT_STATUS.md) and [`ROADMAP.md`](ROADMAP.md) for detailed subsystem status, benchmarks, and ongoing work toward **locked 60 FPS** and full-game completion.

Credits and upstream acknowledgements are in [`CREDITS.md`](CREDITS.md).
