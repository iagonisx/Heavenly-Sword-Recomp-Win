# Heavenly Sword — Recompilação Estática para Windows x64 (Vulkan)

🌐 [English](README.md) · **Português (BR)**

Um port nativo para **Windows x64 (Vulkan)** de **Heavenly Sword** (PS3, disco `BCUS98132`, v01.00), construído via recompilação estática: o código original PowerPC (PPU) e Cell SPU é traduzido para C/C++ e compilado em um executável nativo x86-64 com renderização em Vulkan. **Não é um emulador.**

> [!NOTE]
> **Fork e Créditos:** Este repositório é um **fork focado em Windows x64 (Vulkan)** do projeto [erikomis/heavenly-sword-recomp](https://github.com/erikomis/heavenly-sword-recomp), construído sobre o [ps3recomp](https://github.com/sp00nznet/ps3recomp) v0.20.0.
>
> **Projeto em Andamento (Acelerado por IA):** Este port está **em desenvolvimento ativo** com o objetivo de atingir **60 FPS nativos e estáveis** no jogo inteiro. O desenvolvimento e as otimizações desta versão Windows x64 foram **acelerados por IA**.

> **Aviso Legal:** Este repositório **não contém dados do jogo, firmware, chaves da Sony nem código traduzido do jogo**. Você precisa usar sua própria cópia legítima de Heavenly Sword (`BCUS98132`) para compilar localmente. Projeto feito por fãs, sem afiliação com a Sony Interactive Entertainment ou Ninja Theory.

---

## Desempenho Atual e Hardware Testado

Testado no **Windows 11 x64**:
- **CPU:** AMD Ryzen 5 5600X (6C/12T, AVX2 + FMA)
- **GPU:** AMD Radeon RX 6750 XT (Vulkan 1.4)

| Cenário | Desempenho Atual | Observações |
| --- | --- | --- |
| Boot / Logos | **60 FPS** | Cravado (`~16.6 ms`) |
| Menu Principal e Cutscenes | **30 FPS** | Limite nativo do jogo para menus/cutscenes (`~33.0 ms`) |
| Gameplay In-Game | **45 – 56 FPS** | Jogável e estável; objetivo em andamento: **60 FPS cravados** |
| Batalhas com Multidão (~4.800 draws/f) | **21 – 29 FPS** | Alvo contínuo de otimização single-thread PPU/RSX |

---

## Recursos (Release Windows x64 Vulkan)

- **Recompilação Estática Completa (PPU + SPU):**
  - `53.470` funções PPU otimizadas com `tools/lift_opt.py` (`cr,drain,nan,noalias,so,tail`, `[[clang::musttail]]`, `__restrict`) e compiladas com Clang 19.1.5 `-O3 -mavx2 -mfma`.
  - ELFs SPU embutidos (Havok Collide + patch anti-freeze `slot_rereq`, FMOD Ex SPU Mixer, Havok Integrate), Policy Module do WWS Job Manager (`0x231CD5AA1CB29C4D`) e todos os `12` módulos de jobs WWS (`4.399` funções SPU, `0` instruções não suportadas).
  - Caminho rápido nativo `SPU_FLOAT_RZ=1` em x86-64 (MXCSR RZ+FTZ+DAZ com SSE/FMA 4-wide).
- **Backend Vulkan Nativo e Pipeline Assíncrono:**
  - Shaders originais de PS3 compilados para SPIR-V via LunarG Vulkan SDK (`glslang` + `SPIRV-Tools-opt`) com cache persistente de SPIR-V e pipelines Vulkan.
  - Thread assíncrona de apresentação Win32 (`rsx_present_thread.h`), batching assíncrono em 2 slots (`VK_DRAW_BATCH_ASYNC=1`), cache de descritores (`VK_DESC_CACHE`), destruição adiada de buffers/imagens e `frame_clock_wait` sub-milissegundo no Windows.
- **Menu de Configurações Gráficas no Jogo (`F2`):**
  - Abra a qualquer momento dentro do jogo apertando **`F2`** ou antes de iniciar pelo atalho [`Configurar Graficos (Heavenly Sword).cmd`](Configurar%20Graficos%20%28Heavenly%20Sword%29.cmd):
    - **Resolução Interna:** `720p (1x)`, `1080p (1.5x)`, `1440p (2x)`, `4K / 2160p (3x)`
    - **Anti-Aliasing:** **SMAA 1x (High)** — aplica ao vivo no jogo
    - **Nitidez:** **AMD FidelityFX CAS** (etapa RCAS do FSR, `0%–100%`) — aplica ao vivo no jogo
    - **Vibrance e Contraste** — aplicam ao vivo no jogo
    - **Modo de Tela:** Janela, Sem Bordas, Tela Cheia (`F11` / `Alt+Enter`), Proporção (`16:9`, `21:9`, `Auto`) e contador de FPS na barra de título.
    - **Trava de FPS (`PS3_FPS_CAP`):** Alterna ao vivo entre **Desbloqueado** (`45–56 FPS`) e **30 FPS Cravado (Sincronizado a 2 VBlanks)** para **100% de velocidade real** sem câmera lenta — ideal para dobrar para 60 FPS com **AMD Fluid Motion Frames (AFMF 2)** ou Lossless Scaling.
- **Controles e Áudio:**
  - Suporte nativo a **XInput** (`XInput1_4.dll`) + teclado/mouse remapeáveis via [`port/input.toml`](port/input.toml).
  - Áudio nativo via **WASAPI** com sincronização elástica (`AUDIO_ELASTIC=1`).

---

## Como Executar (Windows x64)

1. Coloque seu `EBOOT.elf` descriptografado e os arquivos do disco (`PS3_GAME/`) em `work/` e compile `work\build_win\HeavenlySwordRecomp.exe` (VS 2022 LLVM Clang 19+, CMake, Ninja, LunarG Vulkan SDK).
2. Abra [`Play Heavenly Sword.cmd`](Play%20Heavenly%20Sword.cmd) (ou execute `powershell -File tools\play_win.ps1`).
3. Aperte **`F2`** no jogo para abrir o menu gráfico ou **`F11` / `Alt+Enter`** para tela cheia.

---

## Status do Projeto

Veja [`docs/PROJECT_STATUS.md`](docs/PROJECT_STATUS.md) e [`ROADMAP.md`](ROADMAP.md) para detalhes técnicos, benchmarks e próximos passos rumo aos **60 FPS nativos**. Créditos completos em [`CREDITS.md`](CREDITS.md).
