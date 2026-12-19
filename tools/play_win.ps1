<#
.SYNOPSIS
    Launches the native Windows x64 Vulkan build of Heavenly Sword (BCUS98132).
#>
param(
    [switch]$VerboseLog,
    [switch]$PaceLog,
    [switch]$SaveLog,
    [switch]$Settings
)

$ErrorActionPreference = "Stop"

$RepoRoot     = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WorkDir      = Join-Path $RepoRoot "work"
$ExePath      = Join-Path $WorkDir "build_win\HeavenlySwordRecomp.exe"
$ElfPath      = Join-Path $WorkDir "EBOOT.elf"
$DiscRoot     = Join-Path $WorkDir "disc"
$Rpcs3Dir     = Join-Path $WorkDir "rpcs3"
$SpirvDir     = Join-Path $WorkDir "cache\spirv"
$PipeGuardDir = Join-Path $WorkDir "cache\pipeguard"
$SettingsFile = Join-Path $Rpcs3Dir "win_settings.ini"
$SettingsGui  = Join-Path $PSScriptRoot "hs_settings.ps1"

if ($Settings) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $SettingsGui -LaunchAfter
}

if (-not (Test-Path $ExePath)) {
    Write-Host "[ERRO] Executavel nativo nao encontrado: $ExePath" -ForegroundColor Red
    Write-Host "Compile primeiro usando work\configure_win.cmd e work\build_win.cmd." -ForegroundColor Yellow
    Read-Host "Pressione Enter para fechar"
    exit 1
}
if (-not (Test-Path $ElfPath)) {
    Write-Host "[ERRO] EBOOT.elf descriptografado nao encontrado em: $ElfPath" -ForegroundColor Red
    Read-Host "Pressione Enter para fechar"
    exit 1
}
if (-not (Test-Path (Join-Path $DiscRoot "PS3_GAME\PARAM.SFO"))) {
    Write-Host "[ERRO] Pasta do disco (PS3_GAME\PARAM.SFO) nao encontrada em: $DiscRoot" -ForegroundColor Red
    Read-Host "Pressione Enter para fechar"
    exit 1
}

New-Item -ItemType Directory -Force -Path `
    (Join-Path $Rpcs3Dir "dev_hdd0\game"), `
    (Join-Path $Rpcs3Dir "dev_hdd0\home\00000001\savedata"), `
    (Join-Path $Rpcs3Dir "dev_hdd1\cache"), `
    $SpirvDir, $PipeGuardDir | Out-Null

$env:PS3_VFS_ROOT                = $DiscRoot
$env:PS3_HDD0_ROOT               = Join-Path $Rpcs3Dir "dev_hdd0"
$env:PS3_HDD1_ROOT               = Join-Path $Rpcs3Dir "dev_hdd1"
$env:PS3_GAMEDATA_ROOT           = $Rpcs3Dir
$env:PS3_BOOT_PATH               = "/dev_bdvd/PS3_GAME/USRDIR/EBOOT.BIN"
$env:PS3_TITLE                   = "Heavenly Sword"
$env:PS3_INPUT_MAP_SAVE          = Join-Path $Rpcs3Dir "input.toml"
$env:PS3_INPUT_MAP               = if (Test-Path $env:PS3_INPUT_MAP_SAVE) { $env:PS3_INPUT_MAP_SAVE } else { Join-Path $RepoRoot "port\input.toml" }
$env:PS3RECOMP_VK_WINDOW         = "1"
$env:PS3RECOMP_VK_GUEST_PROGRAMS = "1"
$env:PS3RECOMP_VK_DIRECT_PRESENT = "1"
$env:GCM_ENGINE_RUNS             = "1"
$env:VK_DRAW_BATCH               = "1"
$env:VK_DRAW_BATCH_ASYNC         = "1"
$env:SPU_FLOAT_RZ                = "1"
$env:PS3RECOMP_SPURS_WORKER_WAKE = "1"
$env:PS3_FRAMECLOCK_US           = "100"
$env:PS3RECOMP_SPIRV_CACHE       = $SpirvDir
$env:PS3RECOMP_VK_PIPE_GUARD     = $PipeGuardDir
$env:PS3RECOMP_VK_PIPELINE_CACHE = Join-Path $WorkDir "cache\vk_pipelines.bin"
$env:AUDIO_ELASTIC               = "1"
$env:PS3_VERBOSE                 = if ($VerboseLog) { "1" } else { "0" }
$env:PS3_WIN_SETTINGS            = $SettingsFile
$env:PS3_SETTINGS_CMD            = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$SettingsGui`""

# Load saved graphics settings from win_settings.ini (F2 menu)
if (Test-Path $SettingsFile) {
    Get-Content $SettingsFile | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            $k = $Matches[1].Trim()
            $v = $Matches[2].Trim()
            if ($k -and $v -ne "") {
                [System.Environment]::SetEnvironmentVariable($k, $v, "Process")
            }
        }
    }
}

if ($PaceLog) {
    $env:RSX_PACE_LOG = "5"
} else {
    Remove-Item Env:RSX_PACE_LOG -ErrorAction SilentlyContinue
}
Remove-Item Env:VK_PRESENT_PROF -ErrorAction SilentlyContinue

$DevFlashCandidates = @(
    (Join-Path $env:APPDATA "EmuDeck\Emulators\RPCS3\dev_flash"),
    (Join-Path $WorkDir "dev_flash")
)
foreach ($cand in $DevFlashCandidates) {
    if (Test-Path $cand) {
        $env:PS3_DEV_FLASH = $cand
        break
    }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  Heavenly Sword (BCUS98132) - Windows x64 Native Vulkan  " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  EXE:        $ExePath"
Write-Host "  ELF:        $ElfPath"
Write-Host "  VFS/Disc:   $DiscRoot"
Write-Host "  SPIR-V:     $SpirvDir"
Write-Host "  Input:      XInput + port\input.toml"
Write-Host "  Atalhos:    F2 = Menu Grafico (SMAA/CAS/Resolucao) | F11 / Alt+Enter = Tela Cheia" -ForegroundColor Yellow
Write-Host ""

$CrashLog   = Join-Path $env:TEMP "heavenly_sword_crash.log"
$SessionLog = Join-Path $env:TEMP "heavenly_sword_session.log"
if (Test-Path $CrashLog)   { Remove-Item $CrashLog -Force -ErrorAction SilentlyContinue }
if (Test-Path $SessionLog) { Remove-Item $SessionLog -Force -ErrorAction SilentlyContinue }

Push-Location $RepoRoot
try {
    if ($SaveLog) {
        $ErrorActionPreference = "Continue"
        & $ExePath $ElfPath 2>&1 | Tee-Object -FilePath $SessionLog
    } else {
        & $ExePath $ElfPath
    }
    $rc = $LASTEXITCODE
    if ($rc -ne 0 -or (Test-Path $CrashLog)) {
        Write-Host ""
        Write-Host "[EXIT] Processo encerrou com codigo $rc" -ForegroundColor Red
        if (Test-Path $CrashLog) {
            Write-Host "Crash log: $CrashLog" -ForegroundColor Yellow
            Get-Content $CrashLog
        }
        Read-Host "Pressione Enter para fechar"
    }
} finally {
    Pop-Location
}
