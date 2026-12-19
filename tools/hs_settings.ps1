<#
.SYNOPSIS
    Heavenly Sword (Windows x64 Vulkan) - Graphics & Performance Settings Menu.
    Can be opened before launching or live in-game via F2.
#>
param(
    [switch]$LaunchAfter
)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$RepoRoot     = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$SettingsDir  = Join-Path $RepoRoot "work\rpcs3"
$SettingsFile = Join-Path $SettingsDir "win_settings.ini"
New-Item -ItemType Directory -Force -Path $SettingsDir | Out-Null

# Defaults
$cfg = @{
    PS3_RES_SCALE   = "720p"
    PS3_AA          = "off"
    PS3_SHARPEN     = "0.00"
    PS3_VIBRANCE    = "0.00"
    PS3_CONTRAST    = "1.00"
    PS3_WINDOW_MODE = "windowed"
    PS3_ASPECT      = "16:9"
    PS3_FPS_CAP     = "0"
    PS3_TITLE_FPS   = "1"
}

if (Test-Path $SettingsFile) {
    Get-Content $SettingsFile | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            $k = $Matches[1].Trim()
            $v = $Matches[2].Trim()
            if ($cfg.ContainsKey($k)) { $cfg[$k] = $v }
        }
    }
}

$bgDark   = [System.Drawing.Color]::FromArgb(20, 20, 24)
$bgPanel  = [System.Drawing.Color]::FromArgb(30, 30, 36)
$fgText   = [System.Drawing.Color]::FromArgb(238, 238, 242)
$fgMuted  = [System.Drawing.Color]::FromArgb(165, 165, 178)
$accent   = [System.Drawing.Color]::FromArgb(200, 16, 46)
$gold     = [System.Drawing.Color]::FromArgb(214, 170, 70)

$form = New-Object System.Windows.Forms.Form
$form.Text = "Heavenly Sword - Configuracoes Graficas (F2)"
$form.Size = New-Object System.Drawing.Size(520, 610)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false
$form.BackColor = $bgDark
$form.ForeColor = $fgText
$form.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
$form.TopMost = $true

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "HEAVENLY SWORD - VULKAN SETTINGS"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $gold
$lblTitle.Location = New-Object System.Drawing.Point(20, 14)
$lblTitle.Size = New-Object System.Drawing.Size(470, 28)
$form.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "SMAA, Nitidez CAS (FSR), Vibrance e Contraste aplicam AO VIVO no jogo."
$lblSub.ForeColor = $fgMuted
$lblSub.Location = New-Object System.Drawing.Point(20, 42)
$lblSub.Size = New-Object System.Drawing.Size(470, 20)
$form.Controls.Add($lblSub)

$y = 74
function Add-ComboRow($label, $items, $selectedVal, $note) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $label
    $lbl.Location = New-Object System.Drawing.Point(20, ($script:y + 3))
    $lbl.Size = New-Object System.Drawing.Size(195, 22)
    $form.Controls.Add($lbl)

    $cb = New-Object System.Windows.Forms.ComboBox
    $cb.DropDownStyle = "DropDownList"
    $cb.BackColor = $bgPanel
    $cb.ForeColor = $fgText
    $cb.Location = New-Object System.Drawing.Point(220, $script:y)
    $cb.Size = New-Object System.Drawing.Size(265, 25)
    foreach ($it in $items) { [void]$cb.Items.Add($it) }
    $idx = 0
    for ($i = 0; $i -lt $items.Count; $i++) {
        if ($items[$i] -like "$selectedVal*") { $idx = $i; break }
    }
    $cb.SelectedIndex = $idx
    $form.Controls.Add($cb)

    if ($note) {
        $n = New-Object System.Windows.Forms.Label
        $n.Text = $note
        $n.ForeColor = $fgMuted
        $n.Font = New-Object System.Drawing.Font("Segoe UI", 8)
        $n.Location = New-Object System.Drawing.Point(220, ($script:y + 26))
        $n.Size = New-Object System.Drawing.Size(270, 16)
        $form.Controls.Add($n)
        $script:y += 48
    } else {
        $script:y += 36
    }
    return $cb
}

function Add-SliderRow($label, $min, $max, $val, $fmtFn) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $label
    $lbl.Location = New-Object System.Drawing.Point(20, ($script:y + 4))
    $lbl.Size = New-Object System.Drawing.Size(195, 22)
    $form.Controls.Add($lbl)

    $tb = New-Object System.Windows.Forms.TrackBar
    $tb.Minimum = $min
    $tb.Maximum = $max
    $tb.Value = [Math]::Max($min, [Math]::Min($max, [int]$val))
    $tb.TickFrequency = [Math]::Max(1, [int](($max - $min) / 10))
    $tb.BackColor = $bgDark
    $tb.Location = New-Object System.Drawing.Point(216, $script:y)
    $tb.Size = New-Object System.Drawing.Size(210, 32)
    $form.Controls.Add($tb)

    $vLbl = New-Object System.Windows.Forms.Label
    $vLbl.Text = (& $fmtFn $tb.Value)
    $vLbl.ForeColor = $gold
    $vLbl.TextAlign = "MiddleRight"
    $vLbl.Location = New-Object System.Drawing.Point(430, ($script:y + 4))
    $vLbl.Size = New-Object System.Drawing.Size(55, 22)
    $form.Controls.Add($vLbl)

    $tb.Add_Scroll({ $vLbl.Text = (& $fmtFn $tb.Value) }.GetNewClosure())
    $script:y += 42
    return $tb
}

$cbRes = Add-ComboRow "Resolucao Interna:" @(
    "720p (1x - Mais FPS)",
    "1080p (1.5x - Full HD)",
    "1440p (2x - Quad HD)",
    "2160p (3x - 4K)"
) $cfg.PS3_RES_SCALE "Requer reiniciar o jogo para mudar a resolucao."

$cbAA = Add-ComboRow "Anti-Aliasing:" @(
    "off (Desligado)",
    "smaa (SMAA 1x High - Ao Vivo)"
) $cfg.PS3_AA $null

$sharpVal = [int]([double]::Parse($cfg.PS3_SHARPEN, [System.Globalization.CultureInfo]::InvariantCulture) * 100)
$tbSharp  = Add-SliderRow "Nitidez AMD CAS / FSR:" 0 100 $sharpVal { param($v) "$v%" }

$vibVal   = [int]([double]::Parse($cfg.PS3_VIBRANCE, [System.Globalization.CultureInfo]::InvariantCulture) * 100)
$tbVib    = Add-SliderRow "Vibrance (Cores):" -100 100 $vibVal { param($v) if ($v -gt 0) { "+$v%" } else { "$v%" } }

$conVal   = [int]([double]::Parse($cfg.PS3_CONTRAST, [System.Globalization.CultureInfo]::InvariantCulture) * 100)
$tbCon    = Add-SliderRow "Contraste:" 50 150 $conVal { param($v) "$v%" }

$cbWin = Add-ComboRow "Modo de Tela:" @(
    "windowed (Janela)",
    "borderless (Sem Bordas)",
    "fullscreen (Tela Cheia)"
) $cfg.PS3_WINDOW_MODE "Atalho no jogo: Alt+Enter ou F11."

$cbAspect = Add-ComboRow "Proporcao (Aspect):" @(
    "16:9 (Padrao)",
    "21:9 (Ultrawide)",
    "auto (Tela Cheia)"
) $cfg.PS3_ASPECT $null

$cbFps = Add-ComboRow "Trava de FPS (Ao Vivo):" @(
    "0 (Desbloqueado - Ate 60 FPS)",
    "30 (30 FPS Cravado - 100% Vel. Real / AFMF 2)"
) $cfg.PS3_FPS_CAP "30 FPS cravado elimina camera lenta e dobra p/ 60 via AFMF 2."

$chkFps = New-Object System.Windows.Forms.CheckBox
$chkFps.Text = "Mostrar FPS na barra de titulo da janela"
$chkFps.Checked = ($cfg.PS3_TITLE_FPS -ne "0")
$chkFps.Location = New-Object System.Drawing.Point(20, $script:y)
$chkFps.Size = New-Object System.Drawing.Size(460, 24)
$form.Controls.Add($chkFps)
$script:y += 32

$lblFg = New-Object System.Windows.Forms.Label
$lblFg.Text = "Frame Gen (RX 6750 XT): ative o AMD Fluid Motion Frames (AFMF 2) no AMD Adrenalin para este executavel (ou Lossless Scaling). O Frame Gen interno do codigo e exclusivo de Apple MetalFX."
$lblFg.ForeColor = $fgMuted
$lblFg.Font = New-Object System.Drawing.Font("Segoe UI", 8.2)
$lblFg.Location = New-Object System.Drawing.Point(20, $script:y)
$lblFg.Size = New-Object System.Drawing.Size(465, 42)
$form.Controls.Add($lblFg)
$script:y += 50

function Save-Settings {
    $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $res = ($cbRes.SelectedItem -split ' ')[0]
    $aa  = ($cbAA.SelectedItem -split ' ')[0]
    $win = ($cbWin.SelectedItem -split ' ')[0]
    $asp = ($cbAspect.SelectedItem -split ' ')[0]
    $fps = ($cbFps.SelectedItem -split ' ')[0]
    $lines = @(
        "PS3_RES_SCALE=$res",
        "PS3_AA=$aa",
        ("PS3_SHARPEN=" + ($tbSharp.Value / 100.0).ToString("0.00", $inv)),
        ("PS3_VIBRANCE=" + ($tbVib.Value / 100.0).ToString("0.00", $inv)),
        ("PS3_CONTRAST=" + ($tbCon.Value / 100.0).ToString("0.00", $inv)),
        "PS3_WINDOW_MODE=$win",
        "PS3_ASPECT=$asp",
        "PS3_FPS_CAP=$fps",
        ("PS3_TITLE_FPS=" + $(if ($chkFps.Checked) { "1" } else { "0" }))
    )
    Set-Content -Path $SettingsFile -Value $lines -Encoding ASCII
}

$btnApply = New-Object System.Windows.Forms.Button
$btnApply.Text = if ($LaunchAfter) { "Salvar e Jogar" } else { "Aplicar Agora" }
$btnApply.BackColor = $accent
$btnApply.ForeColor = [System.Drawing.Color]::White
$btnApply.FlatStyle = "Flat"
$btnApply.FlatAppearance.BorderSize = 0
$btnApply.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btnApply.Location = New-Object System.Drawing.Point(20, $script:y)
$btnApply.Size = New-Object System.Drawing.Size(150, 34)
$btnApply.Add_Click({
    Save-Settings
    $form.DialogResult = [System.Windows.Forms.DialogResult]::OK
    if ($LaunchAfter) { $form.Close() }
})
$form.Controls.Add($btnApply)

$btnReset = New-Object System.Windows.Forms.Button
$btnReset.Text = "Padrao"
$btnReset.BackColor = $bgPanel
$btnReset.ForeColor = $fgText
$btnReset.FlatStyle = "Flat"
$btnReset.Location = New-Object System.Drawing.Point(185, $script:y)
$btnReset.Size = New-Object System.Drawing.Size(130, 34)
$btnReset.Add_Click({
    $cbRes.SelectedIndex = 0
    $cbAA.SelectedIndex = 0
    $tbSharp.Value = 0
    $tbVib.Value = 0
    $tbCon.Value = 100
    $cbWin.SelectedIndex = 0
    $cbAspect.SelectedIndex = 0
    $cbFps.SelectedIndex = 0
    $chkFps.Checked = $true
    Save-Settings
})
$form.Controls.Add($btnReset)

$btnClose = New-Object System.Windows.Forms.Button
$btnClose.Text = "Fechar"
$btnClose.BackColor = $bgPanel
$btnClose.ForeColor = $fgText
$btnClose.FlatStyle = "Flat"
$btnClose.Location = New-Object System.Drawing.Point(355, $script:y)
$btnClose.Size = New-Object System.Drawing.Size(130, 34)
$btnClose.Add_Click({ $form.Close() })
$form.Controls.Add($btnClose)

[void]$form.ShowDialog()
