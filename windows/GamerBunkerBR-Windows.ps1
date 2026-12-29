Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$EngineDir = Join-Path $Root "engine\amd"
$EnvFile = Join-Path $Root "rx580_env.txt"
$SettingsFile = Join-Path $Root "data\7952987A\settings.ini"
$TcFile = Join-Path $Root "tc_o2a.txt"
$CfgFile = Join-Path $Root "gamer_bunker_win.json"
$QrFile = Join-Path $Root "youtube-qr.png"
$YouTubeUrl = "https://www.youtube.com/@GAMER-BUNKER-BR"

$GamePath = ""
$SavedProfile = "pro"
$AppliedProfile = ""
if (Test-Path $CfgFile) {
    try {
        $cfg = Get-Content $CfgFile -Raw | ConvertFrom-Json
        if ($cfg.game_dir) { $GamePath = $cfg.game_dir }
        if ($cfg.profile) { $SavedProfile = $cfg.profile }
        if ($cfg.applied_profile) { $AppliedProfile = $cfg.applied_profile }
    } catch {}
}

$Profiles = @{
    "pro" = @{
        Name = "GAMER BUNKER PRO (45-55 FPS) - Recomendado"
        Desc = "1664x936 + FSR 3.1.6 Performance + FG 2x + Motor 0.5.0 + Zero Manchas + Super Culling/HLOD"
        Res = "1664x936"; Mode = "performance"; Sharp = "0.25"; Rcas = "0.30"; FG = "2x"
        Obj = "0.25"; Grass = "0.25"; SmallCull = "4"; TexUp = "5"; Traffic = "0.20"; Crowd = "0.20"; Lod = "0.18"
        DirShadow = "0.18"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.65"; LodOrphan = "0.45"; LodLod = "0.14"; EnvHd = "0.30"; EnvOrphan = "0.25"; EnvLod = "0.12"
        TerHd = "0.45"; TerOrphan = "0.30"; TerLod = "0.16"
        Prop = "0.30"; GrassM = "0.15"; Veh = "0.65"; BatchLod = "0.10"; BatchSlod = "0.02"
        S1 = "0.05"; S2 = "0.03"; S3 = "0.02"; S4 = "0.01"; Tree = "0.45"
    }
    "bruto" = @{
        Name = "GAMER BUNKER 30 BRUTO (Sem FG) - Menor Latencia & Zero Halo"
        Desc = "1280x720 + FSR 3.1.6 Balanced + FG Off + Motor 0.5.0 + Zero Manchas + Super Culling/HLOD"
        Res = "1280x720"; Mode = "balanced"; Sharp = "0.25"; Rcas = "0.32"; FG = "off"
        Obj = "0.25"; Grass = "0.25"; SmallCull = "4"; TexUp = "5"; Traffic = "0.15"; Crowd = "0.15"; Lod = "0.14"
        DirShadow = "0.16"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.60"; LodOrphan = "0.40"; LodLod = "0.12"; EnvHd = "0.28"; EnvOrphan = "0.22"; EnvLod = "0.10"
        TerHd = "0.40"; TerOrphan = "0.25"; TerLod = "0.14"
        Prop = "0.28"; GrassM = "0.12"; Veh = "0.60"; BatchLod = "0.08"; BatchSlod = "0.02"
        S1 = "0.04"; S2 = "0.02"; S3 = "0.02"; S4 = "0.01"; Tree = "0.40"
    }
    "realismo" = @{
        Name = "GAMER BUNKER REALISMO (936p) - Visual Top"
        Desc = "1664x936 + FSR 3.1.6 Balanced + FG 2x + Motor 0.5.0 + Zero Manchas + Maximo Detalhe"
        Res = "1664x936"; Mode = "balanced"; Sharp = "0.25"; Rcas = "0.30"; FG = "2x"
        Obj = "0.5"; Grass = "0.25"; SmallCull = "2"; TexUp = "5"; Traffic = "0.25"; Crowd = "0.25"; Lod = "0.18"
        DirShadow = "0.26"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.70"; LodOrphan = "0.55"; LodLod = "0.20"; EnvHd = "0.42"; EnvOrphan = "0.35"; EnvLod = "0.16"
        TerHd = "0.55"; TerOrphan = "0.40"; TerLod = "0.20"
        Prop = "0.40"; GrassM = "0.30"; Veh = "0.70"; BatchLod = "0.14"; BatchSlod = "0.04"
        S1 = "0.08"; S2 = "0.05"; S3 = "0.04"; S4 = "0.02"; Tree = "0.55"
    }
}

function Apply-Profile($key) {
    $p = $Profiles[$key]
    if (Test-Path $SettingsFile) {
        $txt = Get-Content $SettingsFile -Raw
        $reps = @{
            "resolution" = $p.Res
            "upscaler_mode" = $p.Mode
            "upscaler_sharpening" = $p.Sharp
            "frame_generation" = $p.FG
            "object_detail_distance" = $p.Obj
            "grass_lod" = $p.Grass
            "small_cull_threshold" = $p.SmallCull
            "texture_upgrades_a_frame" = $p.TexUp
            "texture_detail" = "2 levels down"
            "tree_quality" = "medium"
            "shadow_alpha_shadow_quality" = "medium"
            "texture_distance_buildings" = "0.5"
            "texture_distance_objects" = "0.5"
            "texture_distance_high_mat" = "0.5"
            "texture_distance_medium_mat" = "0.5"
            "texture_distance_low_mat" = "0.5"
            "texture_distance_hd_models" = "0.75"
            "texture_distance_lone_hd" = "0.5"
            "global_illumination_quality" = "default"
            "lighting_quality" = "default"
            "reflection_quality" = "default"
            "mirror_quality" = "default"
            "bvh_quality" = "default"
            "ssro_sample_count" = "default"
            "alpha_transmission" = "default"
            "subsurface_scatter_quality" = "default"
            "deepsurface_quality" = "default"
            "pom_quality" = "default"
            "timecycle_quality" = "default"
            "graphics_quality_preset" = "default"
            "water_quality" = "medium"
            "water_simulation_quality" = "medium"
            "water_surface_wave_sim_quality" = "medium"
            "water_reflection_res_x" = "512"
            "water_reflection_res_y" = "256"
        }
        foreach ($k in $reps.Keys) {
            if ($txt -match "(?m)^\s*$k\s*=") {
                $txt = [regex]::Replace($txt, "(?m)^(\s*$k\s*=\s*).*$", "`${1}$($reps[$k])")
            } else {
                $txt = $txt.TrimEnd() + "`r`n$k = $($reps[$k])"
            }
        }
        Set-Content -Path $SettingsFile -Value $txt -Encoding UTF8
    }
    $tcLines = @(
        "dir_shadow_num_cascades 1"
        "dir_shadow_distance_multiplier $($p.DirShadow)"
        "dir_shadow_use_low_resolution 1"
        "light_shadow_highest_drawable_lod 2"
        "water_rendering_low_quality 1"
        "reflection_occlusion_enabled 0"
        "reflection_probe_view_distance $($p.ReflDist)"
        "reflection_lod_range_start $($p.ReflStart)"
        "reflection_lod_range_end $($p.ReflEnd)"
        "lod_mult_hd $($p.LodHd)"
        "lod_mult_orphanhd $($p.LodOrphan)"
        "lod_mult_lod $($p.LodLod)"
        "lod_mult_slod1 $($p.S1)"
        "lod_mult_slod2 $($p.S2)"
        "lod_mult_slod3 $($p.S3)"
        "lod_mult_slod4 $($p.S4)"
        "lod_mult_environment_hd $($p.EnvHd)"
        "lod_mult_environment_orphanhd $($p.EnvOrphan)"
        "lod_mult_environment_lod $($p.EnvLod)"
        "lod_mult_environment_slod1 $($p.S1)"
        "lod_mult_environment_slod2 $($p.S2)"
        "lod_mult_environment_slod3 $($p.S3)"
        "lod_mult_environment_slod4 $($p.S4)"
        "lod_mult_terrain_hd $($p.TerHd)"
        "lod_mult_terrain_orphanhd $($p.TerOrphan)"
        "lod_mult_terrain_lod $($p.TerLod)"
        "lod_mult_terrain_slod1 $($p.S1)"
        "lod_mult_terrain_slod2 $($p.S2)"
        "lod_mult_terrain_slod3 $($p.S3)"
        "lod_mult_terrain_slod4 $($p.S4)"
        "lod_mult_prop $($p.Prop)"
        "lod_mult_grass $($p.GrassM)"
        "lod_mult_vehicle $($p.Veh)"
        "lod_mult_batch_lod $($p.BatchLod)"
        "lod_mult_batch_slod $($p.BatchSlod)"
        "tree_imposter_dist_scale $($p.Tree)"
        "hair_quality 1"
    )
    Set-Content -Path $TcFile -Value ($tcLines -join "`r`n") -Encoding ASCII
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Gamer Bunker BR v2.5 - GTA VI (Motor 0.5.0 Windows 10/11 + Anti-Crash & Zero Verde/Roxo)"
$form.Size = New-Object System.Drawing.Size(720, 565)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(14, 18, 30)
$form.ForeColor = [System.Drawing.Color]::White
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "GAMER BUNKER BR v2.5"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
$lblTitle.Location = New-Object System.Drawing.Point(20, 14)
$lblTitle.AutoSize = $true
$form.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "LITE LAUNCHER WINDOWS 10/11  |  MOTOR 0.5.0 + NOITE CORRIGIDA + RX 580/590"
$lblSub.Font = New-Object System.Drawing.Font("Segoe UI", 8.5, [System.Drawing.FontStyle]::Bold)
$lblSub.ForeColor = [System.Drawing.Color]::FromArgb(0, 229, 255)
$lblSub.Location = New-Object System.Drawing.Point(22, 54)
$lblSub.AutoSize = $true
$form.Controls.Add($lblSub)

if (Test-Path $QrFile) {
    $pic = New-Object System.Windows.Forms.PictureBox
    $pic.Image = [System.Drawing.Image]::FromFile($QrFile)
    $pic.SizeMode = "StretchImage"
    $pic.Size = New-Object System.Drawing.Size(92, 92)
    $pic.Location = New-Object System.Drawing.Point(595, 14)
    $form.Controls.Add($pic)
}

$lblYt = New-Object System.Windows.Forms.Label
$lblYt.Text = "@GAMER-BUNKER-BR"
$lblYt.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$lblYt.ForeColor = [System.Drawing.Color]::FromArgb(255, 107, 129)
$lblYt.Location = New-Object System.Drawing.Point(438, 20)
$lblYt.AutoSize = $true
$form.Controls.Add($lblYt)

$btnYt = New-Object System.Windows.Forms.Button
$btnYt.Text = "Abrir Canal YouTube"
$btnYt.BackColor = [System.Drawing.Color]::FromArgb(229, 45, 39)
$btnYt.ForeColor = [System.Drawing.Color]::White
$btnYt.FlatStyle = "Flat"
$btnYt.Location = New-Object System.Drawing.Point(438, 50)
$btnYt.Size = New-Object System.Drawing.Size(148, 34)
$btnYt.Add_Click({ Start-Process $YouTubeUrl })
$form.Controls.Add($btnYt)

# Game folder selector
$lblPath = New-Object System.Windows.Forms.Label
$lblPath.Text = "Pasta 'Game' do GTA VI (onde fica game_scarlett_master.exe):"
$lblPath.Location = New-Object System.Drawing.Point(22, 118)
$lblPath.AutoSize = $true
$form.Controls.Add($lblPath)

$txtPath = New-Object System.Windows.Forms.TextBox
$txtPath.Text = $GamePath
$txtPath.Location = New-Object System.Drawing.Point(22, 142)
$txtPath.Size = New-Object System.Drawing.Size(550, 26)
$txtPath.BackColor = [System.Drawing.Color]::FromArgb(24, 30, 48)
$txtPath.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($txtPath)

$btnBrowse = New-Object System.Windows.Forms.Button
$btnBrowse.Text = "Procurar..."
$btnBrowse.Location = New-Object System.Drawing.Point(582, 141)
$btnBrowse.Size = New-Object System.Drawing.Size(105, 28)
$btnBrowse.BackColor = [System.Drawing.Color]::FromArgb(32, 42, 68)
$btnBrowse.ForeColor = [System.Drawing.Color]::White
$btnBrowse.FlatStyle = "Flat"
$btnBrowse.Add_Click({
    $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($fbd.ShowDialog() -eq "OK") { $txtPath.Text = $fbd.SelectedPath }
})
$form.Controls.Add($btnBrowse)

# Profile selector (3 profiles matching Linux launcher!)
$lblProf = New-Object System.Windows.Forms.Label
$lblProf.Text = "Perfil de Desempenho / Qualidade:"
$lblProf.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$lblProf.Location = New-Object System.Drawing.Point(22, 186)
$lblProf.AutoSize = $true
$form.Controls.Add($lblProf)

$cmbProfile = New-Object System.Windows.Forms.ComboBox
$cmbProfile.DropDownStyle = "DropDownList"
$cmbProfile.Location = New-Object System.Drawing.Point(22, 212)
$cmbProfile.Size = New-Object System.Drawing.Size(490, 28)
$cmbProfile.BackColor = [System.Drawing.Color]::FromArgb(24, 30, 48)
$cmbProfile.ForeColor = [System.Drawing.Color]::White
$cmbProfile.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$ProfileOrder = @("pro", "bruto", "realismo")
foreach ($k in $ProfileOrder) { [void]$cmbProfile.Items.Add($Profiles[$k].Name) }
$selIdx = [Array]::IndexOf($ProfileOrder, $SavedProfile)
if ($selIdx -lt 0) { $selIdx = 0 }
$cmbProfile.SelectedIndex = $selIdx
$form.Controls.Add($cmbProfile)

$btnReset = New-Object System.Windows.Forms.Button
$btnReset.Text = "Restaurar Padrao"
$btnReset.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnReset.BackColor = [System.Drawing.Color]::FromArgb(42, 54, 84)
$btnReset.ForeColor = [System.Drawing.Color]::White
$btnReset.FlatStyle = "Flat"
$btnReset.Location = New-Object System.Drawing.Point(522, 211)
$btnReset.Size = New-Object System.Drawing.Size(165, 29)
$btnReset.Add_Click({
    $pk = $ProfileOrder[$cmbProfile.SelectedIndex]
    Apply-Profile $pk
    $script:AppliedProfile = $pk
    @{ game_dir = $txtPath.Text.Trim(); profile = $pk; applied_profile = $pk } | ConvertTo-Json | Set-Content -Path $CfgFile -Encoding UTF8
    $lblDesc.Text = "Padrao restaurado: $($Profiles[$pk].Desc)"
    [System.Windows.Forms.MessageBox]::Show("Padrao do perfil '$($Profiles[$pk].Name)' restaurado com sucesso!", "Gamer Bunker BR")
})
$form.Controls.Add($btnReset)

$lblDesc = New-Object System.Windows.Forms.Label
$lblDesc.Text = "$($Profiles[$ProfileOrder[$selIdx]].Desc)  |  Alteracoes feitas no jogo ficam salvas!"
$lblDesc.ForeColor = [System.Drawing.Color]::FromArgb(0, 229, 255)
$lblDesc.Location = New-Object System.Drawing.Point(22, 248)
$lblDesc.Size = New-Object System.Drawing.Size(665, 24)
$form.Controls.Add($lblDesc)

$cmbProfile.Add_SelectedIndexChanged({
    $k = $ProfileOrder[$cmbProfile.SelectedIndex]
    $lblDesc.Text = "$($Profiles[$k].Desc)  |  Alteracoes feitas no jogo ficam salvas!"
})

$tdrVal = 2
try {
    $reg = Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" -Name "TdrDelay" -ErrorAction SilentlyContinue
    if ($reg -and $reg.TdrDelay) { $tdrVal = [int]$reg.TdrDelay }
} catch {}
$tdrStatus = if ($tdrVal -ge 8) { "Anti-Crash GPU (TdrDelay ${tdrVal}s): ATIVO" } else { "Anti-Crash GPU (TdrDelay ${tdrVal}s padrao): clique em 'Corrigir Anti-Crash' abaixo!" }

$lblInfo = New-Object System.Windows.Forms.Label
$lblInfo.Text = "v2.5 Motor 0.5.0 (Noite + TV + Luz Interna + +12% FPS + Zero Crash Memoria/Colisoes): MESH_IB=64 +`nAMBIENT_ALONE/ROUGH + --stream-budget 2800 + KEPT_MIPS=128 + Perto Nitido + Celular do Jason.`n$tdrStatus"
$lblInfo.ForeColor = if ($tdrVal -ge 8) { [System.Drawing.Color]::FromArgb(140, 240, 185) } else { [System.Drawing.Color]::FromArgb(255, 213, 79) }
$lblInfo.Location = New-Object System.Drawing.Point(22, 282)
$lblInfo.Size = New-Object System.Drawing.Size(665, 65)
$form.Controls.Add($lblInfo)

$btnFix = New-Object System.Windows.Forms.Button
$btnFix.Text = if ($tdrVal -ge 8) { "Anti-Crash Windows Ativo (TdrDelay ${tdrVal}s)" } else { "Corrigir Anti-Crash Windows (TdrDelay 10s + Firewall 8087)" }
$btnFix.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btnFix.BackColor = if ($tdrVal -ge 8) { [System.Drawing.Color]::FromArgb(26, 94, 58) } else { [System.Drawing.Color]::FromArgb(196, 98, 0) }
$btnFix.ForeColor = [System.Drawing.Color]::White
$btnFix.FlatStyle = "Flat"
$btnFix.Location = New-Object System.Drawing.Point(22, 355)
$btnFix.Size = New-Object System.Drawing.Size(665, 36)
$btnFix.Add_Click({
    $fixBat = Join-Path $Root "Anti-Crash-Windows-Admin.bat"
    if (Test-Path $fixBat) {
        Start-Process -FilePath $fixBat -WorkingDirectory $Root
    } else {
        Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command "New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDelay -PropertyType DWord -Value 10 -Force | Out-Null; New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDdiDelay -PropertyType DWord -Value 10 -Force | Out-Null; Write-Host ''TdrDelay = 10s aplicado! Reinicie o PC uma vez.'' -ForegroundColor Green; Pause"'
    }
})
$form.Controls.Add($btnFix)

$btnPhone = New-Object System.Windows.Forms.Button
$btnPhone.Text = "Abrir Celular do Jason (QR Code no Wi-Fi)"
$btnPhone.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$btnPhone.BackColor = [System.Drawing.Color]::FromArgb(0, 151, 178)
$btnPhone.ForeColor = [System.Drawing.Color]::White
$btnPhone.FlatStyle = "Flat"
$btnPhone.Location = New-Object System.Drawing.Point(22, 400)
$btnPhone.Size = New-Object System.Drawing.Size(415, 38)
$btnPhone.Add_Click({
    $bat = Join-Path $Root "Celular-do-Jason-Windows.bat"
    if (Test-Path $bat) { Start-Process -FilePath $bat -WorkingDirectory $Root }
})
$form.Controls.Add($btnPhone)

$btnPix = New-Object System.Windows.Forms.Button
$btnPix.Text = "Apoiar GPU (LivePix)"
$btnPix.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btnPix.BackColor = [System.Drawing.Color]::FromArgb(230, 145, 0)
$btnPix.ForeColor = [System.Drawing.Color]::Black
$btnPix.FlatStyle = "Flat"
$btnPix.Location = New-Object System.Drawing.Point(447, 400)
$btnPix.Size = New-Object System.Drawing.Size(165, 38)
$btnPix.Add_Click({ Start-Process "https://livepix.gg/gamerbunkerbr" })
$form.Controls.Add($btnPix)

$btnAbout = New-Object System.Windows.Forms.Button
$btnAbout.Text = "Sobre"
$btnAbout.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnAbout.BackColor = [System.Drawing.Color]::FromArgb(32, 42, 68)
$btnAbout.ForeColor = [System.Drawing.Color]::White
$btnAbout.FlatStyle = "Flat"
$btnAbout.Location = New-Object System.Drawing.Point(618, 400)
$btnAbout.Size = New-Object System.Drawing.Size(69, 38)
$btnAbout.Add_Click({
    [System.Windows.Forms.MessageBox]::Show("Gamer Bunker BR v2.5 (Versao modificada, GPL-3.0)`nCanal Oficial: https://www.youtube.com/@GAMER-BUNKER-BR`n`nBase de motor: Acontese AMD Legacy 0.5.0 (Equipe Acontese)`nCodigo-fonte original: https://git.gtahub.st/baianoleek2/acontese-amd-legacy`nDiscord da base: https://discord.gg/nJYdTDy462`nDetalhes completos em PROVENANCE.md e LICENSE.", "Sobre - Gamer Bunker BR v2.5")
})
$form.Controls.Add($btnAbout)

$btnPlay = New-Object System.Windows.Forms.Button
$btnPlay.Text = "JOGAR GTA VI  -  GAMER BUNKER BR v2.5"
$btnPlay.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$btnPlay.BackColor = [System.Drawing.Color]::FromArgb(255, 46, 136)
$btnPlay.ForeColor = [System.Drawing.Color]::White
$btnPlay.FlatStyle = "Flat"
$btnPlay.Location = New-Object System.Drawing.Point(22, 448)
$btnPlay.Size = New-Object System.Drawing.Size(665, 56)
$btnPlay.Add_Click({
    $g = $txtPath.Text.Trim()
    $exe = Join-Path $g "game_scarlett_master.exe"
    if (-not (Test-Path $exe)) {
        [System.Windows.Forms.MessageBox]::Show("Selecione a pasta 'Game' que contem game_scarlett_master.exe!", "Gamer Bunker BR")
        return
    }
    $pk = $ProfileOrder[$cmbProfile.SelectedIndex]
    $p = $Profiles[$pk]
    if ((-not (Test-Path $SettingsFile)) -or ($script:AppliedProfile -ne $pk)) {
        Apply-Profile $pk
        $script:AppliedProfile = $pk
    }
    @{ game_dir = $g; profile = $pk; applied_profile = $script:AppliedProfile } | ConvertTo-Json | Set-Content -Path $CfgFile -Encoding UTF8

    $logs = Join-Path $Root "logs"
    New-Item -ItemType Directory -Force -Path $logs | Out-Null
    Get-Content $EnvFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $kv = $line.Split("=", 2)
            $val = $kv[1].Replace("{launcher}", $Root).Replace("{logs}", $logs)
            [System.Environment]::SetEnvironmentVariable($kv[0].Trim(), $val, "Process")
        }
    }
    # Motor 0.5.0 Windows (Noite + TV + Luz Interna + +12% FPS + Zero Crash de memoria/colisoes):
    [System.Environment]::SetEnvironmentVariable("VKD3D_CONFIG", "no_staggered_submit", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_IB", "64", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_SOFT", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_PSO_DEDUP", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_ARG_DEDUP", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_SKIP_EMPTY_LISTS", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_LATE_WATER", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_ASYNC_COMPUTE", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_ASYNC_PASS", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_STALL_S", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_STACKS_AT_KILL", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PHASE_RATE", "24:0;25:0;26:0;44:0;40:0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT", "0.8", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ONCE", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_MOST", "1.2", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ROOM", "1.2", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ALONE", "1.15", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ROUGH", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_CHROMA_SCRUB", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_OPAQUE_STATS", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_GCN_FLOAT", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FRAME_CAP", "30", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_EVEN_PACING", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_KEPT_MIPS_MB", "128", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_COPYBACK_RATE", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PIPELINE_COLD_THREADS", "2", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PRELOAD_THREADS", "6", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_COPY_MEMO", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_TEXTURE_AT_CACHE", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FSR_RCAS", $p.Rcas, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_TRAFFIC_DENSITY", $p.Traffic, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_CROWD_DENSITY", $p.Crowd, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_LOD_SCALE", $p.Lod, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_GAME_DIR", $g, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DATA_DIR", (Join-Path $Root "data"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_CACHE_DIR", (Join-Path $Root "cache"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FSR_PATH", (Join-Path $EngineDir "fsr"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DITTOSR_PATH", (Join-Path $EngineDir "dittosr"), "Process")
    $larpExe = Join-Path $EngineDir "larp.exe"
    if (-not (Test-Path $larpExe)) {
        [System.Windows.Forms.MessageBox]::Show("Arquivo engine\amd\larp.exe nao encontrado! Verifique se voce extraiu o ZIP inteiro ou se o Windows Defender/antivirus colocou em quarentena.", "Gamer Bunker BR - Erro")
        return
    }
    $playLog = Join-Path $logs "play.log"
    try {
        $proc = Start-Process -FilePath $larpExe -ArgumentList "run `"$exe`" --stream-budget 2800 --execute -- -skipToIIS" -WorkingDirectory $EngineDir -PassThru
        Start-Sleep -Seconds 3
        if ($proc.HasExited) {
            $tail = ""
            if (Test-Path $playLog) { $tail = (Get-Content $playLog -Tail 12) -join "`n" }
            [System.Windows.Forms.MessageBox]::Show("O jogo fechou logo ao iniciar (codigo $($proc.ExitCode)).`n`nCausas comuns no Windows 10:`n1. Instale o Visual C++ Redistributable 2015-2022 (x64)`n2. Atualize o driver da placa de video (Vulkan/DX12)`n3. Clique em 'Corrigir Anti-Crash Windows'`n`nLog:`n$tail", "Gamer Bunker BR - Diagnostico")
            return
        }
        $form.Close()
    } catch {
        [System.Windows.Forms.MessageBox]::Show("Falha ao iniciar larp.exe: $($_.Exception.Message)", "Gamer Bunker BR - Erro")
    }
})
$form.Controls.Add($btnPlay)

[void]$form.ShowDialog()
