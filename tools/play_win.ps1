# Launch the native Windows x64 Vulkan static recompilation of Heavenly Sword (BCUS98132).
# Usage:
#   tools\play_win.ps1 [-Fullscreen] [-Fps 60] [-Volume 100] [-VerboseLog]
param(
    [switch]$Fullscreen,
    [int]$Fps = 60,
    [int]$Volume = 100,
    [switch]$VerboseLog
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$exe  = Join-Path $root "work\port\build\Infamous2Recomp.exe"
$dll  = Join-Path $root "work\port\build\Infamous2Game.dll"
$elf  = Join-Path $root "work\EBOOT.elf"

if (-not (Test-Path -LiteralPath $exe)) { throw "Engine executable not found: $exe" }
if (-not (Test-Path -LiteralPath $dll)) { throw "Compiled game module not found: $dll" }
if (-not (Test-Path -LiteralPath $elf)) { throw "Decrypted ELF not found: $elf" }

$devFlash = "H:\Emulation\storage\rpcs3\dev_flash"
if (-not (Test-Path -LiteralPath $devFlash)) {
    $alt = Join-Path $root "work\dev_flash"
    if (Test-Path -LiteralPath $alt) { $devFlash = $alt }
}

$sessionDir = Join-Path $root ("work\play\" + (Get-Date -Format "yyyy-MM-dd_HH-mm-ss"))
New-Item -ItemType Directory -Force $sessionDir | Out-Null
New-Item -ItemType Directory -Force (Join-Path $root "work\rpcs3\dev_hdd0\game") | Out-Null
New-Item -ItemType Directory -Force (Join-Path $root "work\rpcs3\dev_hdd0\home\00000001\savedata") | Out-Null
New-Item -ItemType Directory -Force (Join-Path $root "work\rpcs3\dev_hdd1\cache") | Out-Null
New-Item -ItemType Directory -Force (Join-Path $root "work\shader_cache") | Out-Null

$env:PS3_VFS_ROOT                = Join-Path $root "work\disc"
$env:PS3_HDD0_ROOT               = Join-Path $root "work\rpcs3\dev_hdd0"
$env:PS3_HDD1_ROOT               = Join-Path $root "work\rpcs3\dev_hdd1"
$env:PS3_GAMEDATA_ROOT           = Join-Path $root "work\rpcs3"
$env:PS3_DEV_FLASH               = $devFlash
$env:PS3_BOOT_PATH               = "/dev_bdvd/PS3_GAME/USRDIR/EBOOT.BIN"
$env:PS3_TITLE                   = "Heavenly Sword"
$env:PS3_INPUT_MAP               = Join-Path $root "port\input.toml"
$env:PS3_OVERLAY_INI             = Join-Path $root "work\rpcs3\overlay.ini"
$env:PS3_SHADER_CACHE_DIR        = Join-Path $root "work\shader_cache"
$env:AUDIO_ELASTIC               = "1"

# Pure ps3recomp Vulkan path (disable inFAMOUS 2-specific native hooks; avoid GcKernel::Present timeout)
$env:PS3_NATIVE_JOBS             = "0"
$env:PS3_NATIVE_CULL             = "0"
$env:PS3_NATIVE_ANIM             = "0"
$env:PS3_D                       = "0"
$env:PS3_D_TICK                  = "0"
$env:PS3_PC_J204                 = "0"
$env:PS3RECOMP_RSX_SPLIT         = "0"
$env:PS3_RSX_SPLIT               = "0"
$env:GCM_FLIP_IMMEDIATE          = "1"

$env:PS3RECOMP_VK_WINDOW         = "1"
$env:PS3RECOMP_VK_GUEST_PROGRAMS = "1"
$env:SDL_GAMECONTROLLER_USE_BUTTON_LABELS = "0"
$env:SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS = "1"
$env:PS3_VERBOSE                 = if ($VerboseLog) { "1" } else { "0" }

$defaults = "PS3RECOMP_FPS_CAP=$Fps;PS3_AUDIO_VOLUME=$Volume;PS3RECOMP_RENDER_SCALE=1.0"
if ($Fullscreen) { $defaults += ";PS3RECOMP_VK_FULLSCREEN=1" }
$env:PS3_OVERLAY_DEFAULTS = $defaults

Write-Host "Starting Heavenly Sword (BCUS98132) [Windows x64 Vulkan]..." -ForegroundColor Cyan
Write-Host "  F1 = FPS HUD | F2 = Settings Menu | Alt+Enter / F11 = Fullscreen"
Write-Host "  Logs: $sessionDir"

$stdoutLog = Join-Path $sessionDir "stdout.log"
$stderrLog = Join-Path $sessionDir "stderr.log"

$p = Start-Process -FilePath $exe `
    -ArgumentList "`"$elf`"" `
    -WorkingDirectory (Join-Path $root "work\port\build") `
    -RedirectStandardOutput $stdoutLog `
    -RedirectStandardError $stderrLog `
    -NoNewWindow `
    -PassThru `
    -Wait

exit $p.ExitCode
