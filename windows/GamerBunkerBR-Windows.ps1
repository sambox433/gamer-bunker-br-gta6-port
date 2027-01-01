$ErrorActionPreference = "Stop"

try {
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$EngineDir = Join-Path $Root "engine\amd"
$EnvFile = Join-Path $Root "rx580_env.txt"
$SettingsFile = Join-Path $Root "data\7952987A\settings.ini"
$TcFile = Join-Path $Root "tc_o2a.txt"
$VisualFile = Join-Path $Root "visual_1c.txt"
$LogsDir = Join-Path $Root "logs"
$CacheDir = Join-Path $Root "cache"
$CfgFile = Join-Path $Root "gamer_bunker_win.json"
$GlobalCfgDir = Join-Path $env:LOCALAPPDATA "GamerBunkerBR"
$GlobalCfgFile = Join-Path $GlobalCfgDir "config.json"
$QrFile = Join-Path $Root "youtube-qr.png"
$AppVersion = "v5.5"
$GitHubApiUrl = "https://api.github.com/repos/sambox433/gamer-bunker-br-gta6-port/releases/latest"
$YouTubeUrl = "https://www.youtube.com/@GAMER-BUNKER-BR"

# Desbloqueia automaticamente arquivos baixados da internet (Mark-of-the-Web) sem precisar clique manual
try { Get-ChildItem -LiteralPath $Root -Recurse -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue } catch {}

function Invoke-AutoDllRepair {
    $dllFix = Join-Path $Root "Corrigir-DLL-e-Erros-Windows.bat"
    $antiCrash = Join-Path $Root "Anti-Crash-Windows-Admin.bat"
    if (Test-Path -LiteralPath $dllFix) {
        Start-Process -FilePath $dllFix -WorkingDirectory $Root -Verb RunAs -Wait
        return $true
    } elseif (Test-Path -LiteralPath $antiCrash) {
        Start-Process -FilePath $antiCrash -WorkingDirectory $Root -Verb RunAs -Wait
        return $true
    }
    return $false
}

function Resolve-GameDir($raw) {
    if (-not $raw) { return "" }
    $s = ([string]$raw).Trim().Trim('"').Trim("'").TrimEnd('\', '/')
    if (-not $s) { return "" }
    if ((Test-Path -LiteralPath $s -PathType Leaf) -and ([System.IO.Path]::GetFileName($s) -ieq "game_scarlett_master.exe")) {
        return (Split-Path -Parent $s)
    }
    if (Test-Path -LiteralPath (Join-Path $s "game_scarlett_master.exe") -PathType Leaf) {
        return $s
    }
    $sub = Join-Path $s "Game"
    if (Test-Path -LiteralPath (Join-Path $sub "game_scarlett_master.exe") -PathType Leaf) {
        return $sub
    }
    if (Test-Path -LiteralPath $s -PathType Container) {
        $kids = Get-ChildItem -LiteralPath $s -Directory -ErrorAction SilentlyContinue
        foreach ($k in $kids) {
            if (Test-Path -LiteralPath (Join-Path $k.FullName "game_scarlett_master.exe") -PathType Leaf) {
                return $k.FullName
            }
            $kGame = Join-Path $k.FullName "Game"
            if (Test-Path -LiteralPath (Join-Path $kGame "game_scarlett_master.exe") -PathType Leaf) {
                return $kGame
            }
        }
    }
    return ""
}

function Save-LauncherCfg($gameDir, $profile, $appliedProfile, $enableMods) {
    $obj = @{
        game_dir = $gameDir
        profile = $profile
        applied_profile = $appliedProfile
        enable_mods = [bool]$enableMods
    }
    $json = $obj | ConvertTo-Json
    try { Set-Content -Path $CfgFile -Value $json -Encoding UTF8 } catch {}
    try {
        New-Item -ItemType Directory -Force -Path $GlobalCfgDir | Out-Null
        Set-Content -Path $GlobalCfgFile -Value $json -Encoding UTF8
    } catch {}
}

function Get-FileTailText($path, $lines) {
    if (-not (Test-Path -LiteralPath $path)) { return "" }
    try {
        $content = Get-Content -LiteralPath $path -Tail $lines -ErrorAction SilentlyContinue
        if ($content) { return ($content -join "`n").Trim() }
    } catch {}
    return ""
}

function Format-ExitCode($code) {
    try {
        $uCode = [BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$code), 0)
        return ("{0} (0x{1:X8})" -f [int]$code, $uCode)
    } catch {
        return [string]$code
    }
}

$GamePath = ""
$SavedProfile = "pro"
$AppliedProfile = ""
$EnableMods = $true
foreach ($cf in @($CfgFile, $GlobalCfgFile)) {
    if (Test-Path -LiteralPath $cf) {
        try {
            $cfg = Get-Content -LiteralPath $cf -Raw | ConvertFrom-Json
            if (-not $GamePath -and $cfg.game_dir) {
                $r = Resolve-GameDir $cfg.game_dir
                if ($r) { $GamePath = $r }
            }
            if ($cf -eq $CfgFile -or -not (Test-Path -LiteralPath $CfgFile)) {
                if ($cfg.profile) { $SavedProfile = $cfg.profile }
                if ($cfg.applied_profile) { $AppliedProfile = $cfg.applied_profile }
                if ($null -ne $cfg.enable_mods) { $EnableMods = [bool]$cfg.enable_mods }
            }
        } catch {}
    }
}
if (-not $GamePath) {
    try {
        $parent = Split-Path -Parent $Root
        $sibs = Get-ChildItem -LiteralPath $parent -Directory -Filter "Gamer-Bunker-BR-Windows-*" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
        foreach ($sd in $sibs) {
            if ($sd.FullName -eq $Root) { continue }
            $sc = Join-Path $sd.FullName "gamer_bunker_win.json"
            if (Test-Path -LiteralPath $sc) {
                $cfg = Get-Content -LiteralPath $sc -Raw | ConvertFrom-Json
                if ($cfg.game_dir) {
                    $r = Resolve-GameDir $cfg.game_dir
                    if ($r) { $GamePath = $r; break }
                }
            }
        }
    } catch {}
}
if (-not $GamePath) {
    $commonRoots = @(
        "C:\Games", "D:\Games", "E:\Games", "F:\Games",
        "C:\Jogos", "D:\Jogos", "E:\Jogos",
        (Join-Path $env:USERPROFILE "Games"),
        (Join-Path $env:USERPROFILE "Downloads"),
        (Join-Path $env:USERPROFILE "Desktop")
    )
    foreach ($cr in $commonRoots) {
        if ($cr -and (Test-Path -LiteralPath $cr -PathType Container)) {
            $r = Resolve-GameDir $cr
            if ($r) { $GamePath = $r; break }
        }
    }
}

$Profiles = @{
    "pro" = @{
        Name = "GAMER BUNKER PRO (Nitido + Textura Alta + Sombra Leve) - Recomendado"
        Desc = "1920x1080 + DittoSR Perf (0.72) + Textura Alta + Sombras Leves + Streaming Turbo"
        Res = "1920x1080"; Upscaler = "dittosr"; Mode = "performance"; Sharp = "off"; Rcas = "0.32"; FG = "off"; FGType = "mvfg"
        Obj = "0.75"; Grass = "0.35"; SmallCull = "1"; TexUp = "40"; Traffic = "0.25"; Crowd = "0.25"; Lod = "0.45"
        Cascades = "2"; PhaseRate = "24:2;25:0;26:0;44:0"; DirShadow = "0.65"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.80"; LodOrphan = "0.72"; LodLod = "0.55"; EnvHd = "0.85"; EnvLod = "0.90"
        Prop = "0.75"; GrassM = "0.15"; Veh = "0.85"; BatchLod = "0.52"; Tree = "0.48"
    }
    "bruto" = @{
        Name = "GAMER BUNKER 30+ BRUTO (Sem FG) - Maximo FPS Nativo"
        Desc = "1664x936 + DittoSR Perf (0.72) + DirectStorage 384 MB + Sombra Minima"
        Res = "1664x936"; Upscaler = "dittosr"; Mode = "performance"; Sharp = "off"; Rcas = "0.32"; FG = "off"; FGType = "mvfg"
        Obj = "0.5"; Grass = "0.25"; SmallCull = "1"; TexUp = "40"; Traffic = "0.20"; Crowd = "0.20"; Lod = "0.38"
        Cascades = "1"; PhaseRate = "24:0;25:0;26:0;44:0"; DirShadow = "0.45"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.75"; LodOrphan = "0.65"; LodLod = "0.50"; EnvHd = "0.75"; EnvLod = "0.80"
        Prop = "0.65"; GrassM = "0.12"; Veh = "0.80"; BatchLod = "0.48"; Tree = "0.42"
    }
    "realismo" = @{
        Name = "GAMER BUNKER REALISMO (1080p Balanced) - Visual Top"
        Desc = "1920x1080 + DittoSR Balanced + Textura Alta + Streaming Turbo + 2 Cascatas"
        Res = "1920x1080"; Upscaler = "dittosr"; Mode = "balanced"; Sharp = "off"; Rcas = "0.30"; FG = "off"; FGType = "mvfg"
        Obj = "0.75"; Grass = "0.45"; SmallCull = "1"; TexUp = "40"; Traffic = "0.30"; Crowd = "0.30"; Lod = "0.45"
        Cascades = "2"; PhaseRate = "24:2;25:0;26:0;44:0"; DirShadow = "0.85"; ReflDist = "0.35"; ReflStart = "15"; ReflEnd = "40"
        LodHd = "0.82"; LodOrphan = "0.74"; LodLod = "0.60"; EnvHd = "0.85"; EnvLod = "0.90"
        Prop = "0.75"; GrassM = "0.20"; Veh = "0.90"; BatchLod = "0.60"; Tree = "0.52"
    }
}

function Apply-Profile($key) {
    $p = $Profiles[$key]
    if (Test-Path -LiteralPath $SettingsFile) {
        $txt = Get-Content -LiteralPath $SettingsFile -Raw
        $reps = @{
            "resolution" = $p.Res
            "frame_rate" = "60"
            "upscaler" = $p.Upscaler
            "upscaler_mode" = $p.Mode
            "upscaler_sharpening" = $p.Sharp
            "frame_generation" = $p.FG
            "frame_generator" = $p.FGType
            "object_detail_distance" = $p.Obj
            "grass_lod" = $p.Grass
            "small_cull_threshold" = $p.SmallCull
            "texture_upgrades_a_frame" = $p.TexUp
            "texture_detail" = "default"
            "texture_streaming_quality" = "high"
            "texture_quality" = "high"
            "shadow_grass_shadows" = "off"
            "world_height_shadow_quality" = "0"
            "directional_screen_space_shadow_quality" = "0"
            "people_texture_limit" = "high"
            "people_props_texture_limit" = "high"
            "vehicle_texture_limit" = "high"
            "weapon_texture_limit" = "high"
            "tree_quality" = "low"
            "shadow_alpha_shadow_quality" = "low"
            "global_illumination_quality" = "low"
            "lighting_quality" = "medium"
            "reflection_quality" = "low"
            "mirror_quality" = "medium"
            "bvh_quality" = "low"
            "ssro_sample_count" = "default"
            "alpha_transmission" = "low"
            "subsurface_scatter_quality" = "medium"
            "deepsurface_quality" = "medium"
            "pom_quality" = "medium"
            "decal_quality" = "medium"
            "particle_quality" = "medium"
            "hair_gpu_memory_budget" = "low"
            "timecycle_quality" = "low"
            "graphics_quality_preset" = "0"
            "water_quality" = "medium"
            "water_simulation_quality" = "medium"
            "water_surface_wave_sim_quality" = "medium"
            "water_reflection_res_x" = "512"
            "water_reflection_res_y" = "256"
            "texture_distance_distant" = "1"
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
        "dir_shadow_num_cascades $($p.Cascades)"
        "dir_shadow_distance_multiplier $($p.DirShadow)"
        "dir_shadow_use_low_resolution 1"
        "light_shadow_highest_drawable_lod 2"
        "water_rendering_low_quality 1"
        "reflection_occlusion_enabled 1"
        "reflection_probe_view_distance $($p.ReflDist)"
        "reflection_lod_range_start $($p.ReflStart)"
        "reflection_lod_range_end $($p.ReflEnd)"
        "lod_mult_hd $($p.LodHd)"
        "lod_mult_orphanhd $($p.LodOrphan)"
        "lod_mult_lod $($p.LodLod)"
        "lod_mult_environment_hd $($p.EnvHd)"
        "lod_mult_environment_lod $($p.EnvLod)"
        "lod_mult_prop $($p.Prop)"
        "lod_mult_grass $($p.GrassM)"
        "lod_mult_vehicle $($p.Veh)"
        "lod_mult_batch_lod $($p.BatchLod)"
        "tree_imposter_dist_scale $($p.Tree)"
        "hair_quality 1"
    )
    Set-Content -Path $TcFile -Value ($tcLines -join "`r`n") -Encoding ASCII

    $shNear = if ($key -eq "bruto") { "3" } else { "4" }
    $visualLines = @(
        "cascadeshadows.maxCascades $($p.Cascades)"
        "screenshadownear.numsamplesmin $shNear"
        "screenshadownear.numsamplesmax $shNear"
        "screenshadowfar.numsamplesmin 2"
        "screenshadowfar.numsamplesmax 2"
        "worldheightshadow.numsamplesmax 1"
        "imposter.trees.verticalsplit.maxdistance 40"
        "misc.fog.precision 0.60"
        "misc.fog.precision_low 0.40"
    )
    Set-Content -Path $VisualFile -Value ($visualLines -join "`r`n") -Encoding ASCII
}

function Start-GtaProcess($larpExe, $exe, $engineDir, $logs, $useMods) {
    New-Item -ItemType Directory -Force -Path $logs | Out-Null
    New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null
    $playLog = Join-Path $logs "play.log"
    $playErrLog = Join-Path $logs "play_err.log"
    try { if (Test-Path -LiteralPath $playLog) { Remove-Item -LiteralPath $playLog -Force -ErrorAction SilentlyContinue } } catch {}
    try { if (Test-Path -LiteralPath $playErrLog) { Remove-Item -LiteralPath $playErrLog -Force -ErrorAction SilentlyContinue } } catch {}

    [System.Environment]::SetEnvironmentVariable("LARP_NO_MODS", $(if ($useMods) { "0" } else { "1" }), "Process")
    [System.Environment]::SetEnvironmentVariable("VKD3D_SHADER_CACHE_PATH", $CacheDir, "Process")

    $argsStr = "run `"$exe`" --console series-s --stream-budget 3200 --execute -- -skipToIIS"
    $proc = Start-Process -FilePath $larpExe -ArgumentList $argsStr -WorkingDirectory $engineDir -RedirectStandardOutput $playLog -RedirectStandardError $playErrLog -NoNewWindow -PassThru

    $modeTag = if ($useMods) { "c/ F4" } else { "Modo Seguro" }
    for ($i = 1; $i -le 24; $i++) {
        $sec = [Math]::Ceiling($i / 2.0)
        $btnPlay.Text = "INICIANDO GTA VI ($modeTag)... aguarde (${sec}s)"
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 500
        if ($proc.HasExited) { break }
    }
    return $proc
}

$form = New-Object System.Windows.Forms.Form
$form.Text = "Gamer Bunker BR v5.5 - GTA VI (Rosa & Laranja | Auto-Reparo DLL | Mod Menu F4)"
$form.Size = New-Object System.Drawing.Size(720, 605)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(15, 10, 22)
$form.ForeColor = [System.Drawing.Color]::White
$form.FormBorderStyle = "FixedSingle"
$form.MaximizeBox = $false

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "GAMER BUNKER BR v5.5"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = [System.Drawing.Color]::FromArgb(255, 20, 147)
$lblTitle.Location = New-Object System.Drawing.Point(20, 14)
$lblTitle.AutoSize = $true
$form.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "MOD MENU IPTV F4 (UBER + ARMAS + VOZ BR)  |  AUTO-REPARO DLL  |  ROSA & LARANJA"
$lblSub.Font = New-Object System.Drawing.Font("Segoe UI", 8.5, [System.Drawing.FontStyle]::Bold)
$lblSub.ForeColor = [System.Drawing.Color]::FromArgb(255, 130, 30)
$lblSub.Location = New-Object System.Drawing.Point(22, 54)
$lblSub.AutoSize = $true
$form.Controls.Add($lblSub)

if (Test-Path -LiteralPath $QrFile) {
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
    if ($txtPath.Text -and (Test-Path -LiteralPath $txtPath.Text)) {
        $fbd.SelectedPath = $txtPath.Text
    }
    if ($fbd.ShowDialog() -eq "OK") {
        $resolved = Resolve-GameDir $fbd.SelectedPath
        if ($resolved) {
            $txtPath.Text = $resolved
            Save-LauncherCfg $resolved $ProfileOrder[$cmbProfile.SelectedIndex] $script:AppliedProfile $chkMods.Checked
        } else {
            $txtPath.Text = $fbd.SelectedPath
        }
    }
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
    Save-LauncherCfg $txtPath.Text.Trim() $pk $pk $chkMods.Checked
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
$lblInfo.Text = "v5.5 Fix Windows: d3d11.dll (DXVK) embutida em engine\amd para o Mod Menu IPTV F4 funcionar sem crash!`nSe algum PC ainda fechar ao abrir mods, o launcher recupera automaticamente em Modo Seguro.`n$tdrStatus"
$lblInfo.ForeColor = if ($tdrVal -ge 8) { [System.Drawing.Color]::FromArgb(140, 240, 185) } else { [System.Drawing.Color]::FromArgb(255, 213, 79) }
$lblInfo.Location = New-Object System.Drawing.Point(22, 278)
$lblInfo.Size = New-Object System.Drawing.Size(665, 62)
$form.Controls.Add($lblInfo)

$chkMods = New-Object System.Windows.Forms.CheckBox
$chkMods.Text = "Ativar Mod Menu IPTV F4 + Spotify (Fix d3d11.dll embutido - desmarque se precisar Modo Seguro)"
$chkMods.Checked = $EnableMods
$chkMods.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$chkMods.ForeColor = [System.Drawing.Color]::FromArgb(255, 180, 220)
$chkMods.Location = New-Object System.Drawing.Point(22, 344)
$chkMods.Size = New-Object System.Drawing.Size(665, 24)
$chkMods.Add_CheckedChanged({
    Save-LauncherCfg $txtPath.Text.Trim() $ProfileOrder[$cmbProfile.SelectedIndex] $script:AppliedProfile $chkMods.Checked
})
$form.Controls.Add($chkMods)

$btnFix = New-Object System.Windows.Forms.Button
$btnFix.Text = if ($tdrVal -ge 8) { "Anti-Crash Windows Ativo (TdrDelay ${tdrVal}s)" } else { "Corrigir Anti-Crash Windows (TdrDelay 10s + Firewall 8087)" }
$btnFix.Font = New-Object System.Drawing.Font("Segoe UI", 9.5, [System.Drawing.FontStyle]::Bold)
$btnFix.BackColor = if ($tdrVal -ge 8) { [System.Drawing.Color]::FromArgb(26, 94, 58) } else { [System.Drawing.Color]::FromArgb(196, 98, 0) }
$btnFix.ForeColor = [System.Drawing.Color]::White
$btnFix.FlatStyle = "Flat"
$btnFix.Location = New-Object System.Drawing.Point(22, 376)
$btnFix.Size = New-Object System.Drawing.Size(665, 34)
$btnFix.Add_Click({
    if (-not (Invoke-AutoDllRepair)) {
        Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command "New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDelay -PropertyType DWord -Value 10 -Force | Out-Null; New-ItemProperty -Path HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers -Name TdrDdiDelay -PropertyType DWord -Value 10 -Force | Out-Null; Write-Host ''TdrDelay = 10s aplicado! Reinicie o PC uma vez.'' -ForegroundColor Green; Pause"'
    }
})
$form.Controls.Add($btnFix)

$btnPhone = New-Object System.Windows.Forms.Button
$btnPhone.Text = "Celular do Jason (QR)"
$btnPhone.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnPhone.BackColor = [System.Drawing.Color]::FromArgb(0, 151, 178)
$btnPhone.ForeColor = [System.Drawing.Color]::White
$btnPhone.FlatStyle = "Flat"
$btnPhone.Location = New-Object System.Drawing.Point(22, 418)
$btnPhone.Size = New-Object System.Drawing.Size(182, 38)
$btnPhone.Add_Click({
    $bat = Join-Path $Root "Celular-do-Jason-Windows.bat"
    if (Test-Path -LiteralPath $bat) { Start-Process -FilePath $bat -WorkingDirectory $Root }
})
$form.Controls.Add($btnPhone)

$btnUpdate = New-Object System.Windows.Forms.Button
$btnUpdate.Text = "Verificar Atualizacao"
$btnUpdate.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnUpdate.BackColor = [System.Drawing.Color]::FromArgb(46, 125, 50)
$btnUpdate.ForeColor = [System.Drawing.Color]::White
$btnUpdate.FlatStyle = "Flat"
$btnUpdate.Location = New-Object System.Drawing.Point(212, 418)
$btnUpdate.Size = New-Object System.Drawing.Size(150, 38)
$btnUpdate.Add_Click({
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $hdr = @{ "User-Agent" = "GamerBunkerBR-Updater"; "Accept" = "application/vnd.github+json" }
        $rel = Invoke-RestMethod -Uri $GitHubApiUrl -Headers $hdr -TimeoutSec 15
        $remoteTag = [string]$rel.tag_name
        $curNums = ([regex]::Matches($AppVersion, '\d+') | ForEach-Object { [int]$_.Value })
        $remNums = ([regex]::Matches($remoteTag, '\d+') | ForEach-Object { [int]$_.Value })
        $isNewer = $false
        $maxLen = [Math]::Max($curNums.Count, $remNums.Count)
        for ($i = 0; $i -lt $maxLen; $i++) {
            $a = if ($i -lt $curNums.Count) { $curNums[$i] } else { 0 }
            $b = if ($i -lt $remNums.Count) { $remNums[$i] } else { 0 }
            if ($b -gt $a) { $isNewer = $true; break }
            if ($b -lt $a) { break }
        }
        if (-not $isNewer) {
            [System.Windows.Forms.MessageBox]::Show("Voce ja esta na versao mais recente ($AppVersion)!", "Gamer Bunker BR - Atualizacao")
            return
        }
        $asset = $rel.assets | Where-Object { $_.name -like "*Windows*.zip" } | Select-Object -First 1
        if (-not $asset) {
            [System.Windows.Forms.MessageBox]::Show("Nova versao $remoteTag encontrada, mas o ZIP Windows ainda nao esta publicado.", "Gamer Bunker BR")
            return
        }
        $ans = [System.Windows.Forms.MessageBox]::Show("Nova versao disponivel: $remoteTag (atual: $AppVersion)!`n`nDeseja baixar e atualizar automaticamente agora?`n(Seus saves, configuracoes e cache serao 100% preservados!)", "Atualizar Gamer Bunker BR", [System.Windows.Forms.MessageBoxButtons]::YesNo)
        if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) { return }

        $btnUpdate.Text = "Baixando $remoteTag..."
        $btnUpdate.Enabled = $false
        $form.Refresh()

        $tmpDir = Join-Path $env:TEMP ("gbbr_upd_" + [Guid]::NewGuid().ToString("N").Substring(0,8))
        New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null
        $zipPath = Join-Path $tmpDir $asset.name
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath -Headers @{ "User-Agent" = "GamerBunkerBR-Updater" } -UseBasicParsing

        $btnUpdate.Text = "Aplicando arquivos..."
        $form.Refresh()
        $extDir = Join-Path $tmpDir "ext"
        Expand-Archive -Path $zipPath -DestinationPath $extDir -Force
        $pkgRoot = Get-ChildItem -Path $extDir -Directory | Select-Object -First 1
        if (-not $pkgRoot) { throw "Pacote ZIP invalido." }

        # Atualiza motor, mods, scripts e docs preservando data\ (saves/settings), cache\ e gamer_bunker_win.json!
        $copyFiles = @("GamerBunkerBR-Windows.ps1", "GamerBunkerBR-Windows.bat", "GamerBunkerBR-Phone-Windows.ps1", "rx580_env.txt", "visual_1c.txt", "PROVENANCE.md", "LEIA-ME.md")
        foreach ($cf in $copyFiles) {
            $sf = Join-Path $pkgRoot.FullName $cf
            if (Test-Path -LiteralPath $sf) { Copy-Item -LiteralPath $sf -Destination (Join-Path $Root $cf) -Force }
        }
        $srcLarp = Join-Path $pkgRoot.FullName "engine\amd\larp.exe"
        if (Test-Path -LiteralPath $srcLarp) { Copy-Item -LiteralPath $srcLarp -Destination (Join-Path $EngineDir "larp.exe") -Force }
        $srcMods = Join-Path $pkgRoot.FullName "engine\amd\mods"
        if (Test-Path -LiteralPath $srcMods) {
            $dstMods = Join-Path $EngineDir "mods"
            New-Item -ItemType Directory -Force -Path $dstMods | Out-Null
            Copy-Item -Path (Join-Path $srcMods "*") -Destination $dstMods -Recurse -Force
        }
        $srcPatches = Join-Path $pkgRoot.FullName "patches"
        if (Test-Path -LiteralPath $srcPatches) {
            $dstPatches = Join-Path $Root "patches"
            New-Item -ItemType Directory -Force -Path $dstPatches | Out-Null
            Copy-Item -Path (Join-Path $srcPatches "*") -Destination $dstPatches -Recurse -Force
        }
        Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
        $btnUpdate.Text = "Atualizado ($remoteTag)!"
        [System.Windows.Forms.MessageBox]::Show("Atualizado para $remoteTag com sucesso!`nSeus saves e configuracoes foram mantidos. Feche e abra o Gamer Bunker BR novamente.", "Gamer Bunker BR - Sucesso")
    } catch {
        $btnUpdate.Text = "Verificar Atualizacao"
        $btnUpdate.Enabled = $true
        [System.Windows.Forms.MessageBox]::Show("Falha ao atualizar: $($_.Exception.Message)", "Gamer Bunker BR - Aviso")
    }
})
$form.Controls.Add($btnUpdate)

$btnLogs = New-Object System.Windows.Forms.Button
$btnLogs.Text = "Abrir Logs"
$btnLogs.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnLogs.BackColor = [System.Drawing.Color]::FromArgb(62, 74, 108)
$btnLogs.ForeColor = [System.Drawing.Color]::White
$btnLogs.FlatStyle = "Flat"
$btnLogs.Location = New-Object System.Drawing.Point(370, 418)
$btnLogs.Size = New-Object System.Drawing.Size(100, 38)
$btnLogs.Add_Click({
    New-Item -ItemType Directory -Force -Path $LogsDir | Out-Null
    Start-Process "explorer.exe" -ArgumentList "`"$LogsDir`""
})
$form.Controls.Add($btnLogs)

$btnPix = New-Object System.Windows.Forms.Button
$btnPix.Text = "Apoiar (LivePix)"
$btnPix.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnPix.BackColor = [System.Drawing.Color]::FromArgb(230, 145, 0)
$btnPix.ForeColor = [System.Drawing.Color]::Black
$btnPix.FlatStyle = "Flat"
$btnPix.Location = New-Object System.Drawing.Point(478, 418)
$btnPix.Size = New-Object System.Drawing.Size(134, 38)
$btnPix.Add_Click({ Start-Process "https://livepix.gg/gamerbunkerbr" })
$form.Controls.Add($btnPix)

$btnAbout = New-Object System.Windows.Forms.Button
$btnAbout.Text = "Sobre"
$btnAbout.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$btnAbout.BackColor = [System.Drawing.Color]::FromArgb(32, 42, 68)
$btnAbout.ForeColor = [System.Drawing.Color]::White
$btnAbout.FlatStyle = "Flat"
$btnAbout.Location = New-Object System.Drawing.Point(620, 418)
$btnAbout.Size = New-Object System.Drawing.Size(67, 38)
$btnAbout.Add_Click({
    [System.Windows.Forms.MessageBox]::Show("Gamer Bunker BR v5.5 (Motor proprio compilado em Rust/HLSL, GPL-3.0)`nCanal Oficial: https://www.youtube.com/@GAMER-BUNKER-BR`nMod Menu IPTV F4: ViceHook/ViceMenu v0.37.0 (MIT)`nLicenca em LICENSE.", "Sobre - Gamer Bunker BR v5.5")
})
$form.Controls.Add($btnAbout)

$btnPlay = New-Object System.Windows.Forms.Button
$btnPlay.Text = "JOGAR GTA VI  -  GAMER BUNKER BR v5.5"
$btnPlay.Font = New-Object System.Drawing.Font("Segoe UI", 13, [System.Drawing.FontStyle]::Bold)
$btnPlay.BackColor = [System.Drawing.Color]::FromArgb(255, 115, 0)
$btnPlay.ForeColor = [System.Drawing.Color]::White
$btnPlay.FlatStyle = "Flat"
$btnPlay.FlatAppearance.BorderColor = [System.Drawing.Color]::FromArgb(255, 20, 147)
$btnPlay.FlatAppearance.BorderSize = 2
$btnPlay.Location = New-Object System.Drawing.Point(22, 466)
$btnPlay.Size = New-Object System.Drawing.Size(665, 58)
$btnPlay.Add_Click({
    $rawInput = $txtPath.Text.Trim()
    $g = Resolve-GameDir $rawInput
    if (-not $g) {
        [System.Windows.Forms.MessageBox]::Show("Selecione a pasta 'Game' (ou a pasta mae do GTA VI) que contem game_scarlett_master.exe!`n`nPasta informada: $rawInput", "Gamer Bunker BR")
        return
    }
    $txtPath.Text = $g
    $exe = Join-Path $g "game_scarlett_master.exe"
    $pk = $ProfileOrder[$cmbProfile.SelectedIndex]
    $p = $Profiles[$pk]
    $useMods = [bool]$chkMods.Checked
    if ((-not (Test-Path -LiteralPath $SettingsFile)) -or ($script:AppliedProfile -ne $pk)) {
        Apply-Profile $pk
        $script:AppliedProfile = $pk
    }
    Save-LauncherCfg $g $pk $script:AppliedProfile $useMods

    New-Item -ItemType Directory -Force -Path $LogsDir | Out-Null
    New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null
    Get-Content -LiteralPath $EnvFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $kv = $line.Split("=", 2)
            $val = $kv[1].Replace("{launcher}", $Root).Replace("{logs}", $LogsDir)
            [System.Environment]::SetEnvironmentVariable($kv[0].Trim(), $val, "Process")
        }
    }
    # Variaveis calibradas Gamer Bunker BR v5.5 Windows
    [System.Environment]::SetEnvironmentVariable("VKD3D_CONFIG", "no_staggered_submit", "Process")
    [System.Environment]::SetEnvironmentVariable("VKD3D_SHADER_CACHE_PATH", $CacheDir, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_IB", "64", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_SOFT", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_PSO_DEDUP", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MESH_ARG_DEDUP", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_SKIP_EMPTY_LISTS", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_LATE_WATER", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_ASYNC_COMPUTE", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_ASYNC_PASS", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FOG_EARLY", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_STALL_S", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_STACKS_AT_KILL", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PHASE_RATE", ($p.PhaseRate -replace ";40:0$", ""), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_NO_MODS", $(if ($useMods) { "0" } else { "1" }), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_GBBR_COLOR", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PANEL_COLOR", "gamerbunker", "Process")
    [System.Environment]::SetEnvironmentVariable("GBBR_VERSION", "v5.5", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT", "0.68", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ONCE", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_MOST", "0.85", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ROOM", "0.55", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ALONE", "0.90", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ROUGH", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_WINDOW", "100", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_REFLECT", "1.0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_SPECULAR", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_HOLD", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_RAYMISS", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_ALPHA", "0.75", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_AIR", "1.0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FOG_NEUTRAL", "5", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_AMBIENT_CHROMA_SCRUB", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_OPAQUE_STATS", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_GCN_FLOAT", "0", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FRAME_CAP", "60", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_EVEN_PACING", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_KEPT_MIPS_MB", "640", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DSTORAGE_STAGING_MB", "384", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DSTORAGE_WORKERS", "8", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_MIP_BIAS", "auto", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_COPYBACK_RATE", "1", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PIPELINE_COLD_THREADS", "4", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_PRELOAD_THREADS", "8", "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_COPY_MEMO", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_TEXTURE_AT_CACHE", $null, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FSR_RCAS", $p.Rcas, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_TRAFFIC_DENSITY", $p.Traffic, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_CROWD_DENSITY", $p.Crowd, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_LOD_SCALE", $p.Lod, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_GAME_DIR", $g, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DATA_DIR", (Join-Path $Root "data"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_CACHE_DIR", $CacheDir, "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_FSR_PATH", (Join-Path $EngineDir "fsr"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_DITTOSR_PATH", (Join-Path $EngineDir "dittosr"), "Process")
    [System.Environment]::SetEnvironmentVariable("LARP_LOG", "warn", "Process")
    [System.Environment]::SetEnvironmentVariable("DXVK_LOG_LEVEL", "none", "Process")
    [System.Environment]::SetEnvironmentVariable("VKD3D_DEBUG", "none", "Process")

    $larpExe = Join-Path $EngineDir "larp.exe"
    if (-not (Test-Path -LiteralPath $larpExe)) {
        [System.Windows.Forms.MessageBox]::Show("Arquivo engine\amd\larp.exe nao encontrado! Verifique se voce extraiu o ZIP inteiro ou se o Windows Defender/antivirus colocou em quarentena.", "Gamer Bunker BR - Erro")
        return
    }

    $btnPlay.Enabled = $false
    $playLog = Join-Path $LogsDir "play.log"
    $playErrLog = Join-Path $LogsDir "play_err.log"
    $vkLog = Join-Path $LogsDir "vkd3d.log"
    $fellBackSafe = $false

    try {
        $proc = Start-GtaProcess $larpExe $exe $EngineDir $LogsDir $useMods
        if ($proc.HasExited) {
            # Aguarda 1.5s e verifica se o larp.exe fez relaunch (reinicio interno) antes de achar que fechou!
            Start-Sleep -Milliseconds 1500
            $relaunch = Get-Process -Name "larp" -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($relaunch) {
                $proc = $relaunch
            }
        }

        if ($proc.HasExited -and $useMods -and $proc.ExitCode -ne 0) {
            # Auto-recuperacao: se o Mod Menu F4 fechou o jogo com erro real (conflito d3d11.dll/dxgi.dll), tenta Modo Seguro!
            $useMods = $false
            $chkMods.Checked = $false
            Save-LauncherCfg $g $pk $script:AppliedProfile $false
            $fellBackSafe = $true
            $proc = Start-GtaProcess $larpExe $exe $EngineDir $LogsDir $false
            if ($proc.HasExited) {
                Start-Sleep -Milliseconds 1500
                $relaunch2 = Get-Process -Name "larp" -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($relaunch2) { $proc = $relaunch2 }
            }
        }

        if ($proc.HasExited) {
            $codeTxt = Format-ExitCode $proc.ExitCode
            $errTail = Get-FileTailText $playErrLog 15
            $outTail = Get-FileTailText $playLog 15
            $vkTail = Get-FileTailText $vkLog 15
            $diagParts = @()
            if ($errTail) { $diagParts += "--- play_err.log ---`n$errTail" }
            if ($outTail) { $diagParts += "--- play.log ---`n$outTail" }
            if ($vkTail) { $diagParts += "--- vkd3d.log ---`n$vkTail" }
            $diagTxt = if ($diagParts.Count -gt 0) { $diagParts -join "`n`n" } else { "(Nenhum texto gravado nos logs - rode Corrigir-DLL-e-Erros-Windows.bat como Administrador e verifique se o antivirus bloqueou o larp.exe ou se falta o Visual C++ 2015-2022 x64)" }
            if ($diagTxt.Length -gt 1400) { $diagTxt = $diagTxt.Substring($diagTxt.Length - 1400) }

            $btnPlay.Text = "JOGAR GTA VI  -  GAMER BUNKER BR v5.5"
            $btnPlay.Enabled = $true
            if ($proc.ExitCode -eq 0 -and ($outTail -match "leaving the game|preload done")) {
                return
            }
            if ($proc.ExitCode -eq 0 -and $diagParts.Count -eq 0) {
                $ansFix = [System.Windows.Forms.MessageBox]::Show("O jogo fechou com Codigo 0 sem gravar logs (comum quando falta DLL do Visual C++, Defender bloqueou ou falta permissao).`n`nQuer que o launcher execute o Reparador Automatico de DLLs e tente abrir novamente agora?", "Gamer Bunker BR v5.5 - Auto-Reparo", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
                if ($ansFix -eq [System.Windows.Forms.DialogResult]::Yes) {
                    if (Invoke-AutoDllRepair) {
                        $proc = Start-GtaProcess $larpExe $exe $EngineDir $LogsDir $useMods
                        if (-not $proc.HasExited) {
                            $form.Close()
                            return
                        }
                    }
                }
            }
            [System.Windows.Forms.MessageBox]::Show("O jogo fechou logo ao iniciar!`nCodigo de saida: $codeTxt`n`nCausas comuns no Windows 10/11:`n1. Instale o Visual C++ Redistributable 2015-2022 (x64)`n2. Atualize o driver da placa de video (Vulkan/DX12)`n3. Desative antivirus ou adicione a pasta do launcher nas exclusoes`n4. Clique em 'Corrigir Anti-Crash Windows' e reinicie o PC`n`nLogs salvos em: $LogsDir`n`n$diagTxt", "Gamer Bunker BR v5.5 - Diagnostico de Crash")
            return
        }

        if ($useMods) {
            # Inicia ponte leve de controle Spotify/Midia somente quando Mod Menu F4 estiver ativo e o jogo aberto!
            try {
                $spCmdFile = Join-Path $EngineDir "mods\scripts\01_gamer_bunker_br\spotify_cmd.txt"
                $spEsc = $spCmdFile.Replace("'", "''")
                $spBridgeCode = @"
Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class GbbrMedia { [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra); public static void Tap(byte vk){ keybd_event(vk,0,0,UIntPtr.Zero); keybd_event(vk,0,2,UIntPtr.Zero); } }'
`$f = '$spEsc'
`$last = ''
if (Test-Path -LiteralPath `$f) { `$last = (Get-Content -LiteralPath `$f -Raw -ErrorAction SilentlyContinue) }
`$startedAt = Get-Date
while (`$true) {
    Start-Sleep -Milliseconds 180
    `$elapsed = ((Get-Date) - `$startedAt).TotalSeconds
    if (`$elapsed -gt 15 -and -not (Get-Process -Name larp -ErrorAction SilentlyContinue)) { break }
    if (Test-Path -LiteralPath `$f) {
        `$raw = (Get-Content -LiteralPath `$f -Raw -ErrorAction SilentlyContinue)
        if (`$raw -and `$raw -ne `$last) {
            `$last = `$raw
            `$cmd = (`$raw.Trim().Split('|')[0]).ToLower()
            switch (`$cmd) {
                'playpause' { [GbbrMedia]::Tap(0xB3) }
                'next'      { [GbbrMedia]::Tap(0xB0) }
                'prev'      { [GbbrMedia]::Tap(0xB1) }
                'vol_up'    { [GbbrMedia]::Tap(0xAF); [GbbrMedia]::Tap(0xAF) }
                'vol_down'  { [GbbrMedia]::Tap(0xAE); [GbbrMedia]::Tap(0xAE) }
                'open_web'  { Start-Process 'https://open.spotify.com' }
            }
        }
    }
}
"@
                $spBytes = [System.Text.Encoding]::Unicode.GetBytes($spBridgeCode)
                $spEnc = [Convert]::ToBase64String($spBytes)
                Start-Process powershell -WindowStyle Hidden -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-EncodedCommand", $spEnc) | Out-Null
            } catch {}
        }

        if ($fellBackSafe) {
            [System.Windows.Forms.MessageBox]::Show("O Mod Menu F4 fechou o jogo neste PC (incompatibilidade d3d11.dll/dxgi.dll), entao iniciamos automaticamente em Modo Seguro (sem F4)!`nO jogo ja esta rodando e o Modo Seguro foi salvo como padrao.", "Gamer Bunker BR - Modo Seguro Ativado")
        }
        $form.Close()
    } catch {
        $btnPlay.Text = "JOGAR GTA VI  -  GAMER BUNKER BR v5.5"
        $btnPlay.Enabled = $true
        [System.Windows.Forms.MessageBox]::Show("Falha ao iniciar larp.exe: $($_.Exception.Message)", "Gamer Bunker BR - Erro")
    }
})
$form.Controls.Add($btnPlay)

[void]$form.ShowDialog()
} catch {
    $errMsg = "Erro fatal no launcher Gamer Bunker BR v5.5:`r`n$($_.Exception.ToString())`r`n`r`nLinha: $($_.InvocationInfo.ScriptLineNumber)"
    try {
        $fallbackLogs = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "logs"
        New-Item -ItemType Directory -Force -Path $fallbackLogs | Out-Null
        Set-Content -Path (Join-Path $fallbackLogs "launcher_err.log") -Value $errMsg -Encoding ASCII
    } catch {}
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue
        [System.Windows.Forms.MessageBox]::Show($errMsg, "Gamer Bunker BR v5.5 - Erro no Launcher") | Out-Null
    } catch {}
    exit 1
}
