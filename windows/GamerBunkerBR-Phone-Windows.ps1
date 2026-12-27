<#
  Gamer Bunker BR v2.3 — Jason's Companion Phone Server (Windows 10 / 11 Native)
  Zero dependencias externas (usa .NET HttpListener + CopyFromScreen + SendKeys nativos do Windows).
  YouTube: https://www.youtube.com/@GAMER-BUNKER-BR | LivePix: https://livepix.gg/gamerbunkerbr
#>

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

$Port = 8087
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$PhotosDir = Join-Path $Root "photos"
$SkipFile = Join-Path $Root "skip.txt"
$VisualFile = Join-Path $Root "visual_1c.txt"
$CfgFile = Join-Path $Root "gamer_bunker_win.json"
$GoalUrl = "https://raw.githubusercontent.com/sambox433/gamer-bunker-br-gta6-port/main/meta.json"
New-Item -ItemType Directory -Force -Path $PhotosDir | Out-Null

$SkipOnContent = @"
# Gamer Bunker BR - Skip cirurgico apenas de nevoa volumetrica de postes e coronas
15c34c906ac8b908
c3f65a5eb6b8cbb3
aa234683ca380edb
"@
$SkipOffContent = "# Vazio = nada pulado.`r`n"

$script:Events = New-Object System.Collections.ArrayList
$script:GoalCache = @{
    titulo = "Ajude na GPU Nova • Mais mods e videos com qualidade"
    atual = 0.0
    meta = 2000.0
    link_apoio = "https://livepix.gg/gamerbunkerbr"
    atualizado = "2026-12-27"
}
$script:GoalLast = [DateTime]::MinValue

function Add-LogEvent($sender, $text) {
    $null = $script:Events.Insert(0, @{ time = (Get-Date -Format "HH:mm:ss"); sender = $sender; text = $text })
    while ($script:Events.Count -gt 20) { $script:Events.RemoveAt($script:Events.Count - 1) }
}

function Get-LanIP {
    try {
        $sock = New-Object System.Net.Sockets.Socket([System.Net.Sockets.AddressFamily]::InterNetwork, [System.Net.Sockets.SocketType]::Dgram, [System.Net.Sockets.ProtocolType]::Udp)
        $sock.Connect("1.1.1.1", 80)
        $ip = ($sock.LocalEndPoint).Address.ToString()
        $sock.Close()
        return $ip
    } catch { return "127.0.0.1" }
}

function Get-GoalData {
    if (((Get-Date) - $script:GoalLast).TotalSeconds -ge 300) {
        $script:GoalLast = Get-Date
        try {
            $resp = Invoke-RestMethod -Uri $GoalUrl -TimeoutSec 3 -Headers @{ "User-Agent" = "GamerBunkerBR/2.3" }
            if ($resp -and $null -ne $resp.atual) {
                $script:GoalCache = @{
                    titulo = [string]$resp.titulo
                    atual = [double]$resp.atual
                    meta = [double]$resp.meta
                    link_apoio = [string]$resp.link_apoio
                    atualizado = [string]$resp.atualizado
                }
            }
        } catch {}
    }
    return $script:GoalCache
}

function Get-GtaProcess {
    Get-Process | Where-Object { $_.MainWindowTitle -match "Grand Theft Auto|Gamer Bunker|Americas" -and $_.MainWindowTitle -notmatch "Launcher|Celular do Jason" } | Select-Object -First 1
}

function Capture-ScreenJpegBytes($mode = "right") {
    $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
    $sw = $bounds.Width; $sh = $bounds.Height
    if ($mode -eq "full") {
        $cx = 0; $cy = 0; $cw = $sw; $ch = $sh; $outW = 960
    } elseif ($mode -eq "wide") {
        $cw = [int]($sw * 0.44); $ch = [int]($sh * 0.86)
        $cx = $sw - $cw - [int]($sw * 0.01); $cy = [int]($sh * 0.10); $outW = 640
    } else {
        $cw = [int]($sw * 0.28); $ch = [int]($sh * 0.84)
        $cx = [int]($sw * 0.55); $cy = [int]($sh * 0.12); $outW = 480
    }
    $bmp = New-Object System.Drawing.Bitmap($cw, $ch)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($cx, $cy, 0, 0, $bmp.Size)
    $g.Dispose()

    $outH = [int]($ch * ($outW / [double]$cw))
    $scaled = New-Object System.Drawing.Bitmap($outW, $outH)
    $g2 = [System.Drawing.Graphics]::FromImage($scaled)
    $g2.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::Bilinear
    $g2.DrawImage($bmp, 0, 0, $outW, $outH)
    $g2.Dispose(); $bmp.Dispose()

    $ms = New-Object System.IO.MemoryStream
    $scaled.Save($ms, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $scaled.Dispose()
    $bytes = $ms.ToArray(); $ms.Dispose()
    return $bytes
}

function Send-GameKey($keyName) {
    $map = @{
        "phone_toggle" = "{UP}"; "phone_close" = "r"; "up" = "{UP}"; "down" = "{DOWN}"
        "left" = "{LEFT}"; "right" = "{RIGHT}"; "ok" = "{ENTER}"; "back" = "r"
        "cancel_bs" = "{BACKSPACE}"; "camera_f8" = "{F8}"; "aim_e" = "e"; "shoot_y" = "y"
        "interact_g" = "g"; "map_m" = "m"; "pause_esc" = "{ESC}"
    }
    if (-not $map.ContainsKey($keyName)) { return @{ ok = $false; msg = "Tecla invalida" } }
    $proc = Get-GtaProcess
    if (-not $proc) { return @{ ok = $false; msg = "GTA VI nao esta aberto" } }
    try {
        [Microsoft.VisualBasic.Interaction]::AppActivate($proc.Id) | Out-Null
        Start-Sleep -Milliseconds 40
        [System.Windows.Forms.SendKeys]::SendWait($map[$keyName])
        Add-LogEvent "Jason OS" "Comando enviado: $keyName"
        return @{ ok = $true; msg = "Enviado: $keyName" }
    } catch { return @{ ok = $false; msg = $_.Exception.Message } }
}

$HtmlPage = @'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<meta name="theme-color" content="#0a0d18">
<title>Jason Phone — Gamer Bunker BR (Windows)</title>
<style>
  :root { --card: rgba(20,27,46,0.9); --pink:#ff2e88; --cyan:#00e5ff; --green:#00e676; --text:#eef4ff; --muted:#8ea2c8; }
  * { box-sizing:border-box; -webkit-tap-highlight-color:transparent; }
  body { margin:0; font-family:-apple-system,Segoe UI,Roboto,sans-serif; color:var(--text); background:radial-gradient(circle at 15% 10%, rgba(255,46,136,0.22), transparent 45%), linear-gradient(180deg,#0b1022,#070912); display:flex; justify-content:center; min-height:100vh; }
  .phone { width:100%; max-width:440px; padding:10px 14px 86px; }
  .statusbar { display:flex; justify-content:space-between; font-size:12px; font-weight:700; color:var(--muted); padding:4px 4px 10px; }
  .pill { padding:3px 10px; border-radius:999px; font-size:11px; font-weight:800; background:rgba(0,230,118,0.15); color:var(--green); }
  .pill.off { background:rgba(255,82,82,0.15); color:#ff6b6b; }
  .goal-strip { background:rgba(16,22,38,0.92); border:1px solid rgba(255,179,0,0.32); border-radius:16px; padding:9px 12px; margin-bottom:10px; }
  .goal-top { display:flex; justify-content:space-between; align-items:center; gap:8px; font-size:11px; font-weight:700; }
  .goal-cta { text-decoration:none; font-size:10px; font-weight:800; color:#09101c; background:linear-gradient(135deg,#ffd54f,#ff9800); padding:4px 9px; border-radius:999px; white-space:nowrap; }
  .goal-bar { height:5px; border-radius:99px; background:rgba(255,255,255,0.1); margin-top:6px; overflow:hidden; }
  .goal-bar>i { display:block; height:100%; background:linear-gradient(90deg,#ffb300,#ff2e88); }
  .goal-nums { display:flex; justify-content:space-between; font-size:10px; color:var(--muted); font-weight:700; margin-top:5px; }
  .goal-nums b { color:#ffd54f; }
  .hero { background:linear-gradient(135deg,rgba(255,46,136,0.22),rgba(0,229,255,0.15)); border:1px solid rgba(255,255,255,0.12); border-radius:20px; padding:14px 16px; margin-bottom:12px; display:flex; justify-content:space-between; align-items:center; }
  .hero h1 { margin:0; font-size:18px; } .hero .sub { font-size:11px; color:var(--cyan); font-weight:700; }
  .fps-num { font-size:28px; font-weight:900; color:var(--green); text-align:right; line-height:1; }
  .screen { display:none; } .screen.active { display:block; }
  .card { background:var(--card); border:1px solid rgba(255,255,255,0.09); border-radius:20px; padding:14px; margin-bottom:12px; }
  .card h2 { margin:0 0 10px; font-size:13px; text-transform:uppercase; color:var(--cyan); }
  .btn { width:100%; border:none; border-radius:14px; padding:12px; font-size:14px; font-weight:800; color:#fff; cursor:pointer; background:linear-gradient(135deg,var(--pink),#c81d77); margin-bottom:8px; }
  .btn.cyan { background:linear-gradient(135deg,#0097b2,#00c4e8); } .btn.dark { background:rgba(255,255,255,0.1); }
  .dpad { display:grid; grid-template-columns:repeat(3,1fr); gap:8px; max-width:250px; margin:8px auto 10px; }
  .dpad button { height:52px; border-radius:14px; border:1px solid rgba(255,255,255,0.14); background:rgba(255,255,255,0.08); color:#fff; font-size:17px; font-weight:800; cursor:pointer; }
  .dpad button.ok { background:var(--pink); border:none; }
  .row2 { display:grid; grid-template-columns:1fr 1fr; gap:8px; }
  .row3 { display:grid; grid-template-columns:repeat(3,1fr); gap:6px; }
  .photo-item { background:rgba(0,0,0,0.35); border-radius:14px; overflow:hidden; margin-bottom:10px; }
  .photo-item img { width:100%; display:block; }
  .photo-meta { display:flex; justify-content:space-between; padding:8px 10px; font-size:12px; color:var(--muted); }
  .photo-meta a { color:var(--cyan); font-weight:800; text-decoration:none; }
  .dock { position:fixed; bottom:10px; left:50%; transform:translateX(-50%); width:calc(100% - 24px); max-width:416px; background:rgba(15,21,38,0.95); border:1px solid rgba(255,255,255,0.14); border-radius:20px; display:grid; grid-template-columns:repeat(4,1fr); padding:6px; }
  .dock button { background:none; border:none; color:var(--muted); padding:6px 2px; border-radius:14px; font-size:10px; font-weight:700; display:flex; flex-direction:column; align-items:center; cursor:pointer; }
  .dock button.active { color:#fff; background:rgba(255,46,136,0.22); } .dock span { font-size:18px; }
  .toast { position:fixed; top:14px; left:50%; transform:translateX(-50%); background:#00e5ff; color:#05101c; font-weight:800; font-size:12px; padding:8px 14px; border-radius:999px; display:none; z-index:99; }
</style>
</head>
<body>
<div class="toast" id="toast"></div>
<div class="phone">
  <div class="statusbar">
    <div>📶 ViceTel 5G • <span id="clock">--:--</span></div>
    <div class="pill off" id="gamePill"><span id="gameState">AGUARDANDO</span></div>
  </div>
  <div class="goal-strip">
    <div class="goal-top"><span id="goalTitle">🎮 Ajude na GPU Nova • Mais mods e vídeos com qualidade</span><a class="goal-cta" id="goalLink" href="https://livepix.gg/gamerbunkerbr" target="_blank">❤️ Apoiar</a></div>
    <div class="goal-bar"><i id="goalFill" style="width:0%"></i></div>
    <div class="goal-nums"><span>Arrecadado: <b id="goalNow">R$ 0,00</b></span><span>Meta: <b id="goalMax">R$ 2.000,00</b> (<span id="goalPct">0%</span>)</span></div>
  </div>
  <div class="hero">
    <div><h1>JASON PHONE</h1><div class="sub">GAMER BUNKER BR • WINDOWS 10/11</div></div>
    <div><div class="fps-num" id="fpsNum">--</div><div style="font-size:10px;color:var(--muted);text-align:right">FPS</div></div>
  </div>

  <div class="screen active" id="scr-ctrl">
    <div class="card">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
        <h2 style="margin:0">📱 Espelho Ao Vivo — Celular do Jason</h2>
        <button class="btn cyan" id="btnMirror" style="width:auto;margin:0;padding:6px 10px;font-size:11px" onclick="toggleMirror()">▶ LIGAR AO VIVO</button>
      </div>
      <div style="background:#04060c;border-radius:14px;overflow:hidden;border:1px solid rgba(0,229,255,0.28);min-height:170px;display:flex;align-items:center;justify-content:center">
        <img id="mirrorImg" style="width:100%;display:none;max-height:360px;object-fit:contain">
        <div id="mirrorPh" style="color:var(--muted);font-size:12px;text-align:center;padding:20px">Toque em <b>▶ LIGAR AO VIVO</b> para ver a tela real do celular do Jason aqui!</div>
      </div>
      <div class="row3" style="margin-top:8px">
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMode('right')">📱 Só Celular</button>
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMode('wide')">🔍 Amplo</button>
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMode('full')">🖥️ Tela Toda</button>
      </div>
    </div>
    <div class="card">
      <div class="row2" style="margin-bottom:8px">
        <button class="btn cyan" style="margin:0" onclick="sendKey('phone_toggle')">📱 Abrir (▲)</button>
        <button class="btn" style="margin:0" onclick="sendKey('phone_close')">❌ Fechar (R)</button>
      </div>
      <div class="dpad">
        <div></div><button onclick="sendKey('up')">▲</button><div></div>
        <button onclick="sendKey('left')">◄</button><button class="ok" onclick="sendKey('ok')">OK</button><button onclick="sendKey('right')">►</button>
        <button style="font-size:12px" onclick="sendKey('cancel_bs')">⌫</button><button onclick="sendKey('down')">▼</button><button style="font-size:12px;background:rgba(255,46,136,0.35)" onclick="sendKey('phone_close')">R</button>
      </div>
      <div class="row2">
        <button class="btn dark" onclick="sendKey('camera_f8')">🎥 Câmera (F8)</button>
        <button class="btn dark" onclick="sendKey('map_m')">🗺️ Mapa (M)</button>
        <button class="btn dark" onclick="sendKey('aim_e')">🎯 Mirar (E)</button>
        <button class="btn dark" onclick="sendKey('shoot_y')">🔫 Atirar (Y)</button>
      </div>
    </div>
  </div>

  <div class="screen" id="scr-snap">
    <button class="btn" onclick="snapNow()">📸 TIRAR FOTO DO GTA VI AGORA</button>
    <div class="card"><h2>🖼️ Galeria Snapmatic</h2><div id="photoList"></div></div>
  </div>

  <div class="screen" id="scr-tweak">
    <div class="card">
      <h2>🎛️ Otimizador Ao Vivo</h2>
      <button class="btn cyan" id="btnSkip" onclick="toggleSkip()">Alternar Corte de Névoa (skip.txt)</button>
      <div class="row3">
        <button class="btn dark" onclick="setTree(24)">Árvores 24m</button>
        <button class="btn dark" onclick="setTree(36)">Árvores 36m</button>
        <button class="btn dark" onclick="setTree(56)">Árvores 56m</button>
      </div>
      <button class="btn" style="margin-top:8px" onclick="window.open('https://www.youtube.com/@GAMER-BUNKER-BR','_blank')">📺 Abrir Canal @GAMER-BUNKER-BR</button>
    </div>
  </div>

  <div class="screen" id="scr-msgs">
    <div class="card"><h2>💬 Mensagens & Eventos</h2><div id="msgList"></div></div>
  </div>
</div>
<div class="dock">
  <button class="active" id="dk-ctrl" onclick="openTab('ctrl')"><span>📱</span>Jason</button>
  <button id="dk-snap" onclick="openTab('snap')"><span>📸</span>Fotos</button>
  <button id="dk-tweak" onclick="openTab('tweak')"><span>🎛️</span>Otimizar</button>
  <button id="dk-msgs" onclick="openTab('msgs')"><span>💬</span>Log</button>
</div>
<script>
let mirrorOn=false, mode='right', timer=null, skipOn=true;
function toast(m){ const t=document.getElementById('toast'); t.textContent=m; t.style.display='block'; clearTimeout(window._t); window._t=setTimeout(()=>t.style.display='none',2000); }
function openTab(n){ document.querySelectorAll('.screen').forEach(s=>s.classList.remove('active')); document.querySelectorAll('.dock button').forEach(b=>b.classList.remove('active')); document.getElementById('scr-'+n).classList.add('active'); document.getElementById('dk-'+n).classList.add('active'); if(n==='snap') loadPhotos(); if(n!=='ctrl'&&mirrorOn) setMirror(false); }
function setMirror(on){ mirrorOn=on; clearTimeout(timer); document.getElementById('btnMirror').textContent=on?'⏸ PAUSAR':'▶ LIGAR AO VIVO'; if(on){ document.getElementById('mirrorImg').style.display='block'; document.getElementById('mirrorPh').style.display='none'; pollMirror(); } }
function toggleMirror(){ setMirror(!mirrorOn); }
function setMode(m){ mode=m; if(!mirrorOn) setMirror(true); }
function pollMirror(){ if(!mirrorOn) return; const n=new Image(); n.onload=()=>{ if(!mirrorOn) return; document.getElementById('mirrorImg').src=n.src; timer=setTimeout(pollMirror,260); }; n.onerror=()=>{ if(mirrorOn) timer=setTimeout(pollMirror,700); }; n.src='/api/phone_mirror?mode='+mode+'&t='+Date.now(); }
async function api(p,b){ const r=await fetch(p,b?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(b)}:{}); return await r.json(); }
async function sendKey(k){ const r=await api('/api/key',{key:k}); toast(r.msg); }
async function snapNow(){ toast('📸 Capturando...'); const r=await api('/api/snap',{}); if(r.ok){ toast('✅ Foto salva!'); openTab('snap'); loadPhotos(); } }
async function loadPhotos(){ const r=await api('/api/photos'); document.getElementById('photoList').innerHTML=(r.photos||[]).map(p=>`<div class="photo-item"><img src="${p.url}"><div class="photo-meta"><span>${p.name}</span><a href="${p.url}" download="${p.name}">Baixar</a></div></div>`).join('')||'Sem fotos ainda.'; }
async function toggleSkip(){ skipOn=!skipOn; await api('/api/tweak',{skip_haze:skipOn}); toast(skipOn?'Corte névoa LIGADO':'Corte névoa DESLIGADO'); }
async function setTree(v){ await api('/api/tweak',{tree_dist:v}); toast('Árvores: '+v+'m'); }
async function refresh(){
  try {
    const d=await api('/api/status');
    document.getElementById('clock').textContent=d.time;
    const pill=document.getElementById('gamePill'); pill.className=d.game_running?'pill':'pill off';
    document.getElementById('gameState').textContent=d.game_running?'GTA VI AO VIVO':'AGUARDANDO';
    document.getElementById('fpsNum').textContent=d.game_running?(d.fps||'...'):'--';
    if(d.goal){
      const c=Number(d.goal.atual||0), m=Math.max(1,Number(d.goal.meta||2000)), pct=Math.min(100,Math.round((c/m)*1000)/10);
      const f=v=>'R$ '+v.toLocaleString('pt-BR',{minimumFractionDigits:2,maximumFractionDigits:2});
      document.getElementById('goalTitle').textContent='🎮 '+d.goal.titulo;
      document.getElementById('goalNow').textContent=f(c); document.getElementById('goalMax').textContent=f(m);
      document.getElementById('goalPct').textContent=Math.round(pct)+'%'; document.getElementById('goalFill').style.width=pct+'%';
      if(d.goal.link_apoio) document.getElementById('goalLink').href=d.goal.link_apoio;
    }
    document.getElementById('msgList').innerHTML=(d.events||[]).map(e=>`<div style="padding:8px;background:rgba(255,255,255,0.05);border-radius:10px;margin-bottom:6px;font-size:12px"><b style="color:var(--cyan)">${e.sender}</b> (${e.time})<br>${e.text}</div>`).join('');
  } catch(e){}
}
refresh(); setInterval(refresh, 2000);
</script>
</body>
</html>
'@

$Ip = Get-LanIP
$Url = "http://${Ip}:${Port}"
Add-LogEvent "Jason OS" "Servidor Windows ativo em $Url"

# Show QR Code URL window on PC using quick QR image API fallback or clear instruction
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "  GAMER BUNKER BR v2.3 — CELULAR DO JASON (WINDOWS)" -ForegroundColor Magenta
Write-Host "  Abra no navegador do seu celular (mesmo Wi-Fi):" -ForegroundColor White
Write-Host "  $Url" -ForegroundColor Yellow
Write-Host "  YouTube: https://www.youtube.com/@GAMER-BUNKER-BR" -ForegroundColor Cyan
Write-Host "  LivePix: https://livepix.gg/gamerbunkerbr" -ForegroundColor Green
Write-Host "=======================================================" -ForegroundColor Cyan
Write-Host "Dica: Se o celular nao abrir, permita a porta $Port no Firewall do Windows." -ForegroundColor Gray

# Optional tiny QR window (downloads QR PNG locally for display only)
Start-Job -ArgumentList $Url -ScriptBlock {
    param($u)
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $f = New-Object System.Windows.Forms.Form
    $f.Text = "Celular do Jason (QR Code) - Gamer Bunker BR"
    $f.Size = New-Object System.Drawing.Size(370, 440)
    $f.StartPosition = "CenterScreen"
    $f.BackColor = [System.Drawing.Color]::FromArgb(14, 18, 30)
    $f.ForeColor = [System.Drawing.Color]::White
    $l1 = New-Object System.Windows.Forms.Label
    $l1.Text = "CELULAR DO JASON (GTA VI)"
    $l1.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
    $l1.Location = New-Object System.Drawing.Point(40, 14); $l1.AutoSize = $true; $f.Controls.Add($l1)
    $l2 = New-Object System.Windows.Forms.Label
    $l2.Text = "Aponte a camera do celular (mesmo Wi-Fi):`n$u"
    $l2.Location = New-Object System.Drawing.Point(24, 52); $l2.Size = New-Object System.Drawing.Size(310, 42); $f.Controls.Add($l2)
    try {
        $wc = New-Object System.Net.WebClient
        $qrBytes = $wc.DownloadData("https://api.qrserver.com/v1/create-qr-code/?size=250x250&data=" + [Uri]::EscapeDataString($u))
        $ms = New-Object System.IO.MemoryStream(,$qrBytes)
        $pic = New-Object System.Windows.Forms.PictureBox
        $pic.Image = [System.Drawing.Image]::FromStream($ms)
        $pic.SizeMode = "StretchImage"; $pic.Size = New-Object System.Drawing.Size(250, 250)
        $pic.Location = New-Object System.Drawing.Point(52, 102); $f.Controls.Add($pic)
    } catch {}
    $l3 = New-Object System.Windows.Forms.Label
    $l3.Text = "Deixe o terminal aberto enquanto joga! (@GAMER-BUNKER-BR)"
    $l3.Location = New-Object System.Drawing.Point(20, 368); $l3.AutoSize = $true; $f.Controls.Add($l3)
    [void]$f.ShowDialog()
} | Out-Null

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://+:${Port}/")
try {
    $listener.Start()
} catch {
    # Fallback without admin URLACL: bind to local IP + localhost
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:${Port}/")
    $listener.Start()
    Write-Host "[AVISO] Rode como Administrador uma vez para liberar na rede Wi-Fi ($Url)!" -ForegroundColor Yellow
}

while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $req = $ctx.Request; $res = $ctx.Response
    $path = $req.Url.AbsolutePath
    try {
        if ($path -eq "/" -or $path -eq "/index.html") {
            $b = [System.Text.Encoding]::UTF8.GetBytes($HtmlPage)
            $res.ContentType = "text/html; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } elseif ($path -eq "/api/status") {
            $p = Get-GtaProcess
            $fps = 0
            if ($p -and $p.MainWindowTitle -match "(\d+)\s*fps") { $fps = [int]$Matches[1] }
            $obj = @{
                game_running = ($null -ne $p)
                fps = $fps
                time = (Get-Date -Format "HH:mm")
                goal = (Get-GoalData)
                events = @($script:Events)
            } | ConvertTo-Json -Depth 4
            $b = [System.Text.Encoding]::UTF8.GetBytes($obj)
            $res.ContentType = "application/json; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } elseif ($path -eq "/api/phone_mirror") {
            $m = $req.QueryString["mode"]; if (-not $m) { $m = "right" }
            $jpg = Capture-ScreenJpegBytes $m
            $res.ContentType = "image/jpeg"
            $res.OutputStream.Write($jpg, 0, $jpg.Length)
        } elseif ($path -eq "/api/photos") {
            $list = Get-ChildItem $PhotosDir -File | Where-Object { $_.Extension -match "jpg|jpeg|png" } | Sort-Object LastWriteTime -Descending | Select-Object -First 25 | ForEach-Object { @{ name = $_.Name; url = "/photos/$($_.Name)" } }
            $b = [System.Text.Encoding]::UTF8.GetBytes((@{ photos = @($list) } | ConvertTo-Json -Depth 3))
            $res.ContentType = "application/json; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } elseif ($path.StartsWith("/photos/")) {
            $fn = [System.IO.Path]::GetFileName($path.Substring(8))
            $fp = Join-Path $PhotosDir $fn
            if (Test-Path $fp) {
                $bytes = [System.IO.File]::ReadAllBytes($fp)
                $res.ContentType = if ($fn.EndsWith(".png")) { "image/png" } else { "image/jpeg" }
                $res.OutputStream.Write($bytes, 0, $bytes.Length)
            } else { $res.StatusCode = 404 }
        } elseif ($path -eq "/api/key" -and $req.HttpMethod -eq "POST") {
            $sr = New-Object System.IO.StreamReader($req.InputStream)
            $d = $sr.ReadToEnd() | ConvertFrom-Json
            $r = Send-GameKey $d.key
            $b = [System.Text.Encoding]::UTF8.GetBytes(($r | ConvertTo-Json))
            $res.ContentType = "application/json; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } elseif ($path -eq "/api/snap" -and $req.HttpMethod -eq "POST") {
            $jpg = Capture-ScreenJpegBytes "full"
            $fn = "snapmatic_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".jpg"
            [System.IO.File]::WriteAllBytes((Join-Path $PhotosDir $fn), $jpg)
            Add-LogEvent "Snapmatic" "Foto capturada: $fn"
            $b = [System.Text.Encoding]::UTF8.GetBytes((@{ ok = $true; msg = $fn } | ConvertTo-Json))
            $res.ContentType = "application/json; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } elseif ($path -eq "/api/tweak" -and $req.HttpMethod -eq "POST") {
            $sr = New-Object System.IO.StreamReader($req.InputStream)
            $d = $sr.ReadToEnd() | ConvertFrom-Json
            if ($null -ne $d.skip_haze) { Set-Content -Path $SkipFile -Value ($(if ($d.skip_haze) { $SkipOnContent } else { $SkipOffContent })) -Encoding ASCII }
            if ($null -ne $d.tree_dist -and (Test-Path $VisualFile)) {
                $vt = Get-Content $VisualFile -Raw
                $vt = [regex]::Replace($vt, "(imposter\.trees\.verticalsplit\.maxdistance\s+)\d+", "`${1}$($d.tree_dist)")
                Set-Content -Path $VisualFile -Value $vt -Encoding ASCII
            }
            $b = [System.Text.Encoding]::UTF8.GetBytes('{"ok":true}')
            $res.ContentType = "application/json; charset=utf-8"
            $res.OutputStream.Write($b, 0, $b.Length)
        } else { $res.StatusCode = 404 }
    } catch { $res.StatusCode = 500 } finally { $res.Close() }
}
