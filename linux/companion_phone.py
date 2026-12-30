#!/usr/bin/env python3
"""
Gamer Bunker BR — Jason's Companion Phone Server (GTA VI)
Micro-servidor local ultraleve (Python 3 stdlib, ~0.1% CPU) para espelhar telemetria,
Snapmatic/Galeria, controles ao vivo e otimizador hot-reload no celular real via QR Code.
YouTube: https://www.youtube.com/@GAMER-BUNKER-BR
"""

import ctypes
import http.server
import json
import os
import re
import shutil
import socket
import socketserver
import subprocess
import sys
import threading
import time
from datetime import datetime
from pathlib import Path
from urllib.parse import parse_qs, urlparse
import urllib.request

GOAL_REMOTE_URL = "https://raw.githubusercontent.com/sambox433/gamer-bunker-br-gta6-port/main/meta.json"
GOAL_CACHE = {
    "titulo": "Ajude na GPU Nova • Mais mods e vídeos com qualidade",
    "atual": 0.00,
    "meta": 2000.00,
    "link_apoio": "https://livepix.gg/gamerbunkerbr",
    "pix_info": "LivePix oficial: https://livepix.gg/gamerbunkerbr",
    "atualizado": "2026-12-27",
}
GOAL_LAST_FETCH = 0.0
GOAL_LOCK = threading.Lock()


def fetch_goal_async():
    global GOAL_LAST_FETCH
    now = time.time()
    with GOAL_LOCK:
        if now - GOAL_LAST_FETCH < 300:
            return dict(GOAL_CACHE)
        GOAL_LAST_FETCH = now

    def _worker():
        try:
            req = urllib.request.Request(GOAL_REMOTE_URL, headers={"User-Agent": "GamerBunkerBR/2.2"})
            with urllib.request.urlopen(req, timeout=3.0) as resp:
                data = json.loads(resp.read().decode("utf-8", "ignore"))
                if isinstance(data, dict) and "atual" in data and "meta" in data:
                    with GOAL_LOCK:
                        GOAL_CACHE.update(data)
        except Exception:
            pass

    threading.Thread(target=_worker, daemon=True).start()
    with GOAL_LOCK:
        return dict(GOAL_CACHE)

PORT = int(os.environ.get("BUNKER_PHONE_PORT", "8087"))
BASE_DIR = Path.home() / ".local" / "share" / "BunkerBRLauncher"
PHOTOS_DIR = BASE_DIR / "photos"
QR_IMG_PATH = BASE_DIR / "companion-qr.png"
CFG_DIR = Path.home() / ".local" / "share" / "AconteseAMDLegacy" / "app" / "AconteseAMDLegacy"
SKIP_FILE = CFG_DIR / "skip.txt"
VISUAL_FILE = CFG_DIR / "visual_1c.txt"
STATE_FILE = BASE_DIR / "state.json"
LACT_SOCK = "/run/lactd.sock"
GPU_ID = "1002:6FDF-1002:0B31-0000:01:00.0"

SKIP_SHADERS_CONTENT = """# Gamer Bunker BR — Skip cirurgico apenas de nevoa volumetrica de postes e coronas (mantem celular do Jason 100% estavel!)
15c34c906ac8b908
c3f65a5eb6b8cbb3
aa234683ca380edb
"""

SKIP_EMPTY_CONTENT = """# Passes a pular (hashes de shader, um por linha). O motor rele este arquivo a cada 15 quadros.
# Vazio = nada pulado.
"""

EVENTS = []
EVENTS_LOCK = threading.Lock()


def add_event(sender, text, kind="info"):
    with EVENTS_LOCK:
        EVENTS.insert(0, {
            "time": datetime.now().strftime("%H:%M:%S"),
            "sender": sender,
            "text": text,
            "kind": kind,
        })
        del EVENTS[30:]


def get_lan_ip():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("1.1.1.1", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"


def lact_req(obj):
    try:
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        s.settimeout(1.2)
        s.connect(LACT_SOCK)
        s.sendall((json.dumps(obj) + "\n").encode())
        data = b""
        while not data.endswith(b"\n"):
            chunk = s.recv(65536)
            if not chunk:
                break
            data += chunk
        s.close()
        return json.loads(data.decode())
    except Exception:
        return None


def find_gta_window():
    """Find GTA VI X11 window ID and title (with live FPS)."""
    try:
        x11 = ctypes.CDLL("libX11.so.6")
        x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
        x11.XOpenDisplay.restype = ctypes.c_void_p
        x11.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
        x11.XDefaultRootWindow.restype = ctypes.c_ulong
        x11.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
        x11.XInternAtom.restype = ctypes.c_ulong
        x11.XGetWindowProperty.argtypes = [
            ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong, ctypes.c_long, ctypes.c_long,
            ctypes.c_int, ctypes.c_ulong, ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_int),
            ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_ulong), ctypes.POINTER(ctypes.c_void_p),
        ]
        x11.XFree.argtypes = [ctypes.c_void_p]
        x11.XCloseDisplay.argtypes = [ctypes.c_void_p]

        disp_name = os.environ.get("DISPLAY", ":0").encode()
        d = x11.XOpenDisplay(disp_name)
        if not d:
            return None, ""
        root = x11.XDefaultRootWindow(d)

        def gp(win, atom_name):
            at, af, ni, ba, pr = (
                ctypes.c_ulong(), ctypes.c_int(), ctypes.c_ulong(), ctypes.c_ulong(), ctypes.c_void_p()
            )
            rc = x11.XGetWindowProperty(
                d, win, x11.XInternAtom(d, atom_name, 0), 0, 4096, 0, 0,
                ctypes.byref(at), ctypes.byref(af), ctypes.byref(ni), ctypes.byref(ba), ctypes.byref(pr),
            )
            if rc != 0 or not pr.value:
                return None
            res = (
                list((ctypes.c_ulong * ni.value).from_address(pr.value))
                if af.value == 32
                else ctypes.string_at(pr.value, ni.value)
            )
            x11.XFree(pr)
            return res

        wins = gp(root, b"_NET_CLIENT_LIST") or []
        found = (None, "")
        for w in wins:
            nm = gp(w, b"_NET_WM_NAME") or gp(w, b"WM_NAME") or b""
            s = nm.decode("utf-8", "ignore") if isinstance(nm, bytes) else ""
            if ("Americas" in s or "Grand Theft Auto" in s) and "Antigravity" not in s and "GitHub" not in s:
                found = (w, s)
                break
        x11.XCloseDisplay(d)
        return found
    except Exception:
        return None, ""


def read_cpu_stats():
    avg_mhz = 0
    try:
        vals = []
        for line in Path("/proc/cpuinfo").read_text(errors="ignore").splitlines():
            if line.startswith("cpu MHz"):
                vals.append(float(line.split(":", 1)[1].strip()))
        if vals:
            avg_mhz = round(sum(vals) / len(vals))
    except Exception:
        pass

    cpu_temp = None
    try:
        for hw in Path("/sys/class/hwmon").glob("hwmon*"):
            nm = (hw / "name").read_text(errors="ignore").strip() if (hw / "name").exists() else ""
            if nm in ("k10temp", "zenpower", "coretemp"):
                t = hw / "temp1_input"
                if t.exists():
                    cpu_temp = round(int(t.read_text().strip()) / 1000.0, 1)
                    break
    except Exception:
        pass
    return avg_mhz, cpu_temp


def read_skip_enabled():
    try:
        txt = SKIP_FILE.read_text(errors="ignore")
        return any(ln.strip() and not ln.strip().startswith("#") for ln in txt.splitlines())
    except Exception:
        return False


def read_tree_dist():
    try:
        txt = VISUAL_FILE.read_text(errors="ignore")
        m = re.search(r"imposter\.trees\.verticalsplit\.maxdistance\s+(\d+)", txt)
        return int(m.group(1)) if m else 36
    except Exception:
        return 36


def get_telemetry():
    wid, title = find_gta_window()
    fps = 0
    m = re.search(r"(\d+)\s*fps", title, re.I)
    if m:
        fps = int(m.group(1))

    profile = "pro"
    try:
        if STATE_FILE.exists():
            profile = json.loads(STATE_FILE.read_text(errors="ignore")).get("profile", "fluido")
    except Exception:
        pass

    gpu = {
        "clock": 0, "vram_clock": 0, "power": 0.0, "power_cap": 150.0,
        "temp": 0.0, "busy": 0, "vram_used_mb": 0, "vram_total_mb": 8192, "fan": 0,
    }
    st = lact_req({"command": "device_stats", "args": {"id": GPU_ID}})
    if st and st.get("status") == "ok":
        d = st.get("data", {})
        gpu["clock"] = d.get("clockspeed", {}).get("gpu_clockspeed", 0) or 0
        gpu["vram_clock"] = d.get("clockspeed", {}).get("vram_clockspeed", 0) or 0
        gpu["power"] = round(d.get("power", {}).get("current", 0.0) or 0.0, 1)
        gpu["power_cap"] = round(d.get("power", {}).get("cap_current", 150.0) or 150.0, 1)
        gpu["temp"] = round(d.get("temps", {}).get("edge", {}).get("current", 0.0) or 0.0, 1)
        gpu["busy"] = d.get("busy_percent", 0) or 0
        gpu["vram_used_mb"] = round((d.get("vram", {}).get("used", 0) or 0) / 1048576)
        gpu["vram_total_mb"] = round((d.get("vram", {}).get("total", 8589934592) or 8589934592) / 1048576)
        pwm = d.get("fan", {}).get("pwm_current", 0) or 0
        gpu["fan"] = round(pwm * 100 / 255)

    cpu_mhz, cpu_temp = read_cpu_stats()

    return {
        "game_running": wid is not None,
        "window_title": title,
        "fps": fps,
        "profile": profile,
        "gpu": gpu,
        "cpu": {"mhz": cpu_mhz, "temp": cpu_temp},
        "tweaks": {
            "skip_haze": read_skip_enabled(),
            "tree_dist": read_tree_dist(),
            "gpu_boost": gpu["clock"] >= 1300,
        },
        "time": datetime.now().strftime("%H:%M"),
        "events": list(EVENTS[:15]),
        "goal": fetch_goal_async(),
    }


def get_screen_size():
    try:
        x11 = ctypes.CDLL("libX11.so.6")
        x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
        x11.XOpenDisplay.restype = ctypes.c_void_p
        x11.XDefaultScreen.argtypes = [ctypes.c_void_p]
        x11.XDefaultScreen.restype = ctypes.c_int
        x11.XDisplayWidth.argtypes = [ctypes.c_void_p, ctypes.c_int]
        x11.XDisplayHeight.argtypes = [ctypes.c_void_p, ctypes.c_int]
        x11.XCloseDisplay.argtypes = [ctypes.c_void_p]
        d = x11.XOpenDisplay(os.environ.get("DISPLAY", ":0").encode())
        if d:
            s = x11.XDefaultScreen(d)
            w, h = x11.XDisplayWidth(d, s), x11.XDisplayHeight(d, s)
            x11.XCloseDisplay(d)
            if w > 0 and h > 0:
                return w, h
    except Exception:
        pass
    return 1920, 1080


def capture_phone_mirror(mode="right", dx=0, dy=0):
    """Captura em RAM (zero escrita em disco) a regiao do celular do Jason na tela do GTA VI."""
    sw, sh = get_screen_size()
    if mode == "full":
        cw, ch, cx, cy = sw, sh, 0, 0
        vf = "scale=960:-2"
    elif mode == "wide":
        cw = int(sw * 0.44)
        ch = int(sh * 0.86)
        cx = sw - cw - int(sw * 0.01) + dx
        cy = int(sh * 0.10) + dy
        vf = "scale=640:-2"
    else:  # "right" — enquadramento exato do celular do Jason na tela (55%..83% X, 12%..95% Y)
        cw = int(sw * 0.28)
        ch = int(sh * 0.84)
        cx = int(sw * 0.55) + dx
        cy = int(sh * 0.12) + dy
        vf = "scale=480:-2"

    cw = max(160, min(sw, cw - (cw % 2)))
    ch = max(160, min(sh, ch - (ch % 2)))
    cx = max(0, min(sw - cw, cx))
    cy = max(0, min(sh - ch, cy))

    env = os.environ.copy()
    env.setdefault("DISPLAY", ":0")
    env.setdefault("XAUTHORITY", os.path.expanduser("~/.Xauthority"))
    cmd = [
        "ffmpeg", "-loglevel", "error", "-f", "x11grab",
        "-video_size", f"{cw}x{ch}",
        "-i", f"{env['DISPLAY']}.0+{cx},{cy}",
        "-frames:v", "1", "-vf", vf, "-f", "image2pipe", "-vcodec", "mjpeg", "-q:v", "6", "pipe:1",
    ]
    try:
        res = subprocess.run(cmd, env=env, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=3.0)
        if res.returncode == 0 and res.stdout:
            return res.stdout
    except Exception:
        pass
    return None


def send_game_key(key_name):
    allowed = {
        "phone_toggle": "Up",
        "phone_close": "r",
        "up": "Up",
        "down": "Down",
        "left": "Left",
        "right": "Right",
        "ok": "Return",
        "back": "r",
        "cancel_bs": "BackSpace",
        "camera_f8": "F8",
        "aim_e": "e",
        "shoot_y": "y",
        "interact_g": "g",
        "map_m": "m",
        "pause_esc": "Escape",
    }
    xkey = allowed.get(key_name)
    if not xkey:
        return False, "Tecla invalida"
    wid, _ = find_gta_window()
    if not wid:
        return False, "GTA VI nao esta aberto no momento"
    env = os.environ.copy()
    env.setdefault("DISPLAY", ":0")
    env.setdefault("XAUTHORITY", os.path.expanduser("~/.Xauthority"))
    try:
        # Só ativa a janela se o GTA VI NÃO for já a janela ativa (evita piscada do X11/Vulkan!)
        cur = subprocess.run(
            ["xdotool", "getactivewindow"],
            env=env, timeout=1.0, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
        ).stdout.strip()
        if cur != str(wid):
            subprocess.run(
                ["xdotool", "windowactivate", "--sync", str(wid)],
                env=env, timeout=2.5, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
        subprocess.run(
            ["xdotool", "key", "--delay", "60", xkey],
            env=env, timeout=2.5, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
        add_event("Jason OS", f"Comando enviado: {key_name} ({xkey})", "cmd")
        return True, f"Enviado: {xkey}"
    except Exception as e:
        return False, str(e)


def take_snapmatic():
    PHOTOS_DIR.mkdir(parents=True, exist_ok=True)
    ts = datetime.now().strftime("%Y%m%d_%H%M%S")
    fname = f"snapmatic_{ts}.jpg"
    out_path = PHOTOS_DIR / fname
    env = os.environ.copy()
    env.setdefault("DISPLAY", ":0")
    env.setdefault("XAUTHORITY", os.path.expanduser("~/.Xauthority"))

    wid, _ = find_gta_window()
    if wid:
        try:
            subprocess.run(
                ["xdotool", "windowactivate", "--sync", str(wid)],
                env=env, timeout=2.0, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
            time.sleep(0.25)
        except Exception:
            pass

    rc = subprocess.run(
        ["ffmpeg", "-y", "-f", "x11grab", "-i", env["DISPLAY"] + ".0", "-frames:v", "1", "-q:v", "2", str(out_path)],
        env=env, timeout=8, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )
    if rc.returncode == 0 and out_path.exists():
        add_event("Snapmatic", f"Nova foto capturada: {fname}", "photo")
        return True, fname
    return False, "Falha ao capturar tela"


def list_photos():
    PHOTOS_DIR.mkdir(parents=True, exist_ok=True)
    files = sorted(
        [p for p in PHOTOS_DIR.iterdir() if p.suffix.lower() in (".jpg", ".jpeg", ".png")],
        key=lambda p: p.stat().st_mtime,
        reverse=True,
    )
    return [{"name": p.name, "size_kb": round(p.stat().st_size / 1024), "url": f"/photos/{p.name}"} for p in files[:30]]


def set_gpu_boost(enable: bool):
    if enable:
        for cmd in (
            {"command": "set_power_cap", "args": {"id": GPU_ID, "cap": 150.0}},
            {"command": "set_clocks_value", "args": {"id": GPU_ID, "command": {"type": "max_voltage", "value": 1150}}},
            {"command": "set_clocks_value", "args": {"id": GPU_ID, "command": {"type": "max_core_clock", "value": 1400}}},
            {"command": "set_performance_level", "args": {"id": GPU_ID, "performance_level": "high"}},
        ):
            r = lact_req(cmd)
            if r and r.get("status") == "ok":
                lact_req({"command": "confirm_pending_config", "args": {"command": "confirm"}})
        add_event("LACT Turbo", "RX 590 travada em 1400 MHz @ 150 W!", "boost")
        return True
    else:
        r = lact_req({"command": "set_performance_level", "args": {"id": GPU_ID, "performance_level": "auto"}})
        if r and r.get("status") == "ok":
            lact_req({"command": "confirm_pending_config", "args": {"command": "confirm"}})
        add_event("LACT Turbo", "RX 590 em modo Auto (economia)", "info")
        return True


HTML_UI = r"""<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">
<meta name="theme-color" content="#0a0d18">
<meta name="apple-mobile-web-app-capable" content="yes">
<title>Jason Phone — Gamer Bunker BR</title>
<style>
  :root {
    --bg: #080b14;
    --card: rgba(20, 27, 46, 0.88);
    --pink: #ff2e88;
    --cyan: #00e5ff;
    --amber: #ffb300;
    --green: #00e676;
    --text: #eef4ff;
    --muted: #8ea2c8;
  }
  * { box-sizing: border-box; -webkit-tap-highlight-color: transparent; }
  body {
    margin: 0; padding: 0; min-height: 100vh;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    color: var(--text);
    background:
      radial-gradient(circle at 15% 10%, rgba(255,46,136,0.22), transparent 45%),
      radial-gradient(circle at 88% 18%, rgba(0,229,255,0.18), transparent 45%),
      linear-gradient(180deg, #0b1022 0%, #070912 100%);
    display: flex; justify-content: center;
  }
  .phone {
    width: 100%; max-width: 440px; min-height: 100vh;
    display: flex; flex-direction: column; padding: 10px 14px 86px;
  }
  .statusbar {
    display: flex; justify-content: space-between; align-items: center;
    font-size: 12px; font-weight: 700; color: var(--muted);
    padding: 4px 6px 10px;
  }
  .pill {
    display: inline-flex; align-items: center; gap: 6px;
    padding: 3px 10px; border-radius: 999px; font-size: 11px; font-weight: 800;
    background: rgba(0, 230, 118, 0.14); color: var(--green); border: 1px solid rgba(0,230,118,0.35);
  }
  .pill.off { background: rgba(255, 82, 82, 0.14); color: #ff6b6b; border-color: rgba(255,82,82,0.35); }
  .dot { width: 7px; height: 7px; border-radius: 50%; background: currentColor; }

  .goal-strip {
    background: rgba(16, 22, 38, 0.92);
    border: 1px solid rgba(255, 179, 0, 0.30);
    border-radius: 16px;
    padding: 9px 12px;
    margin-bottom: 10px;
  }
  .goal-top {
    display: flex; justify-content: space-between; align-items: center; gap: 8px;
    font-size: 11px; font-weight: 700; color: #f5f8ff;
  }
  .goal-cta {
    flex-shrink: 0; text-decoration: none; font-size: 10px; font-weight: 800;
    color: #09101c; background: linear-gradient(135deg, #ffd54f, #ff9800);
    padding: 4px 9px; border-radius: 999px;
  }
  .goal-nums {
    display: flex; justify-content: space-between; font-size: 10px;
    color: var(--muted); font-weight: 700; margin-top: 5px;
  }
  .goal-nums b { color: #ffd54f; }
  .goal-bar {
    height: 5px; border-radius: 99px; background: rgba(255,255,255,0.09);
    margin-top: 5px; overflow: hidden;
  }
  .goal-bar > i {
    display: block; height: 100%; border-radius: 99px;
    background: linear-gradient(90deg, #ffb300, #ff2e88); transition: width .5s;
  }

  .hero {
    background: linear-gradient(135deg, rgba(255,46,136,0.22), rgba(0,229,255,0.15));
    border: 1px solid rgba(255,255,255,0.12);
    border-radius: 22px; padding: 14px 16px; margin-bottom: 14px;
    display: flex; justify-content: space-between; align-items: center;
  }
  .hero h1 { margin: 0; font-size: 18px; letter-spacing: 0.4px; }
  .hero .sub { font-size: 11px; color: var(--cyan); font-weight: 700; margin-top: 2px; }
  .fps-big {
    text-align: right;
  }
  .fps-big .num { font-size: 30px; font-weight: 900; line-height: 1; color: var(--green); }
  .fps-big .lbl { font-size: 10px; color: var(--muted); font-weight: 700; text-transform: uppercase; }

  .screen { display: none; animation: fade .18s ease; }
  .screen.active { display: block; }
  @keyframes fade { from { opacity: 0; transform: translateY(4px); } to { opacity: 1; transform: none; } }

  .app-grid {
    display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; margin-bottom: 14px;
  }
  .app-btn {
    background: var(--card); border: 1px solid rgba(255,255,255,0.09);
    border-radius: 20px; padding: 14px 8px; text-align: center; cursor: pointer;
    color: var(--text); transition: transform .1s, border-color .15s;
  }
  .app-btn:active { transform: scale(0.95); border-color: var(--cyan); }
  .app-ico { font-size: 28px; display: block; margin-bottom: 6px; }
  .app-name { font-size: 11px; font-weight: 700; color: #dbe6ff; }

  .card {
    background: var(--card); border: 1px solid rgba(255,255,255,0.09);
    border-radius: 20px; padding: 14px; margin-bottom: 12px;
  }
  .card h2 {
    margin: 0 0 10px; font-size: 13px; text-transform: uppercase;
    letter-spacing: 0.8px; color: var(--cyan);
  }
  .stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
  .stat {
    background: rgba(255,255,255,0.04); border-radius: 14px; padding: 10px 12px;
  }
  .stat .k { font-size: 10px; color: var(--muted); font-weight: 700; text-transform: uppercase; }
  .stat .v { font-size: 18px; font-weight: 800; margin-top: 3px; }
  .bar { height: 6px; border-radius: 99px; background: rgba(255,255,255,0.08); margin-top: 6px; overflow: hidden; }
  .bar > i { display: block; height: 100%; background: linear-gradient(90deg, var(--cyan), var(--pink)); border-radius: 99px; transition: width .4s; }

  .btn {
    width: 100%; border: none; border-radius: 14px; padding: 13px 14px;
    font-size: 14px; font-weight: 800; color: #fff; cursor: pointer;
    background: linear-gradient(135deg, var(--pink), #c81d77);
    margin-bottom: 8px; transition: transform .1s;
  }
  .btn:active { transform: scale(0.97); }
  .btn.cyan { background: linear-gradient(135deg, #0097b2, #00c4e8); }
  .btn.dark { background: rgba(255,255,255,0.09); border: 1px solid rgba(255,255,255,0.12); }

  .dpad {
    display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; max-width: 260px; margin: 8px auto 12px;
  }
  .dpad button {
    height: 54px; border-radius: 16px; border: 1px solid rgba(255,255,255,0.14);
    background: rgba(255,255,255,0.08); color: #fff; font-size: 18px; font-weight: 800; cursor: pointer;
  }
  .dpad button.ok { background: var(--pink); border-color: transparent; }
  .dpad button:active { transform: scale(0.94); }
  .action-row { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }

  .photo-list { display: grid; grid-template-columns: 1fr; gap: 10px; }
  .photo-item {
    background: rgba(0,0,0,0.35); border-radius: 14px; overflow: hidden;
    border: 1px solid rgba(255,255,255,0.1);
  }
  .photo-item img { width: 100%; display: block; }
  .photo-meta {
    display: flex; justify-content: space-between; align-items: center;
    padding: 8px 10px; font-size: 12px; color: var(--muted);
  }
  .photo-meta a {
    color: var(--cyan); font-weight: 800; text-decoration: none;
    padding: 4px 10px; border-radius: 8px; background: rgba(0,229,255,0.14);
  }

  .msg-item {
    padding: 10px 12px; border-radius: 14px; background: rgba(255,255,255,0.05);
    margin-bottom: 8px; border-left: 3px solid var(--cyan);
  }
  .msg-top { display: flex; justify-content: space-between; font-size: 11px; color: var(--cyan); font-weight: 800; }
  .msg-body { font-size: 13px; margin-top: 3px; color: #e8efff; }

  .row-toggle {
    display: flex; justify-content: space-between; align-items: center;
    padding: 10px 0; border-bottom: 1px solid rgba(255,255,255,0.07);
  }
  .row-toggle:last-child { border-bottom: none; }

  .dock {
    position: fixed; bottom: 10px; left: 50%; transform: translateX(-50%);
    width: calc(100% - 24px); max-width: 416px;
    background: rgba(15, 21, 38, 0.94); backdrop-filter: blur(12px);
    border: 1px solid rgba(255,255,255,0.14); border-radius: 22px;
    display: grid; grid-template-columns: repeat(5, 1fr); padding: 6px;
    z-index: 99;
  }
  .dock button {
    background: none; border: none; color: var(--muted); cursor: pointer;
    padding: 6px 2px; border-radius: 14px; font-size: 10px; font-weight: 700;
    display: flex; flex-direction: column; align-items: center; gap: 2px;
  }
  .dock button.active { color: #fff; background: rgba(255,46,136,0.22); }
  .dock button span { font-size: 19px; }

  .toast {
    position: fixed; top: 14px; left: 50%; transform: translateX(-50%);
    background: rgba(0, 229, 255, 0.95); color: #05101c; font-weight: 800;
    font-size: 12px; padding: 8px 16px; border-radius: 999px; display: none; z-index: 120;
  }
</style>
</head>
<body>
<div class="toast" id="toast"></div>
<div class="phone">
  <div class="statusbar">
    <div>📶 ViceTel 5G • <span id="clock">--:--</span></div>
    <div class="pill off" id="gamePill"><span class="dot"></span><span id="gameState">OFFLINE</span></div>
  </div>

  <div class="goal-strip" id="goalStrip">
    <div class="goal-top">
      <span id="goalTitle">🎮 Ajude na GPU Nova • Mais mods e vídeos com qualidade</span>
      <a class="goal-cta" id="goalLink" href="https://livepix.gg/gamerbunkerbr" target="_blank">❤️ Apoiar</a>
    </div>
    <div class="goal-bar"><i id="goalFill" style="width:0%"></i></div>
    <div class="goal-nums">
      <span>Arrecadado: <b id="goalNow">R$ 0,00</b></span>
      <span>Meta: <b id="goalMax">R$ 2.000,00</b> (<span id="goalPct">0%</span>)</span>
    </div>
  </div>

  <div class="hero">
    <div>
      <h1>JASON PHONE</h1>
      <div class="sub">GAMER BUNKER BR • LEONIDA OS</div>
    </div>
    <div class="fps-big">
      <div class="num" id="fpsNum">--</div>
      <div class="lbl">FPS BRUTO</div>
    </div>
  </div>

  <!-- HOME -->
  <div class="screen active" id="scr-home">
    <div class="app-grid">
      <button class="app-btn" onclick="openTab('snap')"><span class="app-ico">📸</span><span class="app-name">Snapmatic</span></button>
      <button class="app-btn" onclick="openTab('ctrl')"><span class="app-ico">🎮</span><span class="app-name">Celular Jason</span></button>
      <button class="app-btn" onclick="openTab('perf')"><span class="app-ico">⚡</span><span class="app-name">RX 590 Live</span></button>
      <button class="app-btn" onclick="openTab('tweak')"><span class="app-ico">🎛️</span><span class="app-name">Otimizador</span></button>
      <button class="app-btn" onclick="openTab('msgs')"><span class="app-ico">💬</span><span class="app-name">Mensagens</span></button>
      <button class="app-btn" onclick="window.open('https://www.youtube.com/@GAMER-BUNKER-BR','_blank')"><span class="app-ico">📺</span><span class="app-name">YouTube BR</span></button>
    </div>

    <div class="card">
      <h2>🎵 Rádio Spotify / Música</h2>
      <div id="spNow" style="font-size:13px;color:#00e5ff;font-weight:700;margin-bottom:8px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">Conecte o Spotify no PC...</div>
      <div class="action-row" style="grid-template-columns:repeat(5,1fr);gap:6px">
        <button class="btn dark" style="margin:0;padding:10px 4px;font-size:14px" onclick="spCmd('prev')">⏮</button>
        <button class="btn" style="margin:0;padding:10px 4px;font-size:14px;grid-column:span 2" onclick="spCmd('playpause')">▶ / ⏸</button>
        <button class="btn dark" style="margin:0;padding:10px 4px;font-size:14px" onclick="spCmd('next')">⏭</button>
        <button class="btn cyan" style="margin:0;padding:10px 4px;font-size:12px" onclick="spCmd('open_web')">🌐</button>
      </div>
    </div>

    <div class="card">
      <h2>⚡ Resumo Ao Vivo do PC</h2>
      <div class="stat-grid">
        <div class="stat"><div class="k">RX 590 Clock</div><div class="v" id="hGpuClk">-- MHz</div></div>
        <div class="stat"><div class="k">RX 590 Temp</div><div class="v" id="hGpuTemp">-- °C</div></div>
        <div class="stat"><div class="k">Ryzen 5 5500</div><div class="v" id="hCpuTemp">-- °C</div></div>
        <div class="stat"><div class="k">Perfil Ativo</div><div class="v" id="hProfile" style="font-size:14px">--</div></div>
      </div>
    </div>

    <button class="btn" onclick="snapNow()">📸 TIRAR FOTO DO GTA VI AGORA</button>
    <button class="btn cyan" onclick="sendKey('phone_toggle')">📱 ABRIR CELULAR DO JASON NO JOGO</button>
  </div>

  <!-- SNAPMATIC -->
  <div class="screen" id="scr-snap">
    <button class="btn" onclick="snapNow()">📸 CAPTURAR FOTO DO JOGO AGORA</button>
    <div class="card">
      <h2>🖼️ Galeria Snapmatic do Jason</h2>
      <div class="photo-list" id="photoList"><div style="color:var(--muted);font-size:13px">Carregando galeria...</div></div>
    </div>
  </div>

  <!-- CONTROLLER + LIVE PHONE MIRROR -->
  <div class="screen" id="scr-ctrl">
    <div class="card">
      <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
        <h2 style="margin:0">📱 Espelho Ao Vivo — Celular do Jason</h2>
        <button class="btn cyan" id="btnMirror" style="width:auto;margin:0;padding:6px 12px;font-size:11px" onclick="toggleMirror()">▶ LIGAR AO VIVO</button>
      </div>
      <div style="background:#04060c;border-radius:16px;overflow:hidden;border:1px solid rgba(0,229,255,0.28);min-height:180px;display:flex;align-items:center;justify-content:center;position:relative">
        <img id="mirrorImg" style="width:100%;display:none;max-height:360px;object-fit:contain">
        <div id="mirrorPlaceholder" style="color:var(--muted);font-size:12px;text-align:center;padding:24px">
          Toque em <b>▶ LIGAR AO VIVO</b> acima para ver a tela real do celular do Jason (mensagens, contatos e notificações) direto aqui no seu celular!
        </div>
      </div>
      <div class="action-row" style="grid-template-columns:repeat(3,1fr);margin-top:8px">
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMirrorMode('right')">📱 Só Celular</button>
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMirrorMode('wide')">🔍 Amplo</button>
        <button class="btn dark" style="padding:8px 4px;font-size:11px;margin:0" onclick="setMirrorMode('full')">🖥️ Tela Toda</button>
      </div>
    </div>

    <div class="card">
      <h2>🎮 Controles do Celular do Jason</h2>
      <div class="action-row" style="margin-bottom:8px">
        <button class="btn cyan" style="margin:0" onclick="sendKey('phone_toggle')">📱 Abrir (▲)</button>
        <button class="btn" style="margin:0" onclick="sendKey('phone_close')">❌ Fechar (R)</button>
      </div>
      <div class="dpad">
        <div></div>
        <button onclick="sendKey('up')">▲</button>
        <div></div>
        <button onclick="sendKey('left')">◄</button>
        <button class="ok" onclick="sendKey('ok')">OK</button>
        <button onclick="sendKey('right')">►</button>
        <button style="font-size:12px" onclick="sendKey('cancel_bs')">⌫</button>
        <button onclick="sendKey('down')">▼</button>
        <button style="font-size:12px;background:rgba(255,46,136,0.35)" onclick="sendKey('phone_close')">R</button>
      </div>
      <div class="action-row">
        <button class="btn dark" onclick="sendKey('camera_f8')">🎥 Câmera (F8)</button>
        <button class="btn dark" onclick="sendKey('interact_g')">🤝 Interagir (G)</button>
        <button class="btn dark" onclick="sendKey('map_m')">🗺️ Mapa (M)</button>
        <button class="btn dark" onclick="sendKey('pause_esc')">⏸️ Menu (Esc)</button>
        <button class="btn dark" onclick="sendKey('aim_e')">🎯 Mirar (E)</button>
        <button class="btn dark" onclick="sendKey('shoot_y')">🔫 Atirar (Y)</button>
      </div>
    </div>
  </div>

  <!-- PERFORMANCE -->
  <div class="screen" id="scr-perf">
    <div class="card">
      <h2>🔥 AMD Radeon RX 590 GME (Live)</h2>
      <div class="stat-grid">
        <div class="stat"><div class="k">Core Clock</div><div class="v" id="pGpuClk">-- MHz</div></div>
        <div class="stat"><div class="k">VRAM Clock</div><div class="v" id="pVramClk">-- MHz</div></div>
        <div class="stat"><div class="k">Uso GPU</div><div class="v" id="pGpuBusy">--%</div><div class="bar"><i id="bGpuBusy" style="width:0%"></i></div></div>
        <div class="stat"><div class="k">Temperatura</div><div class="v" id="pGpuTemp">-- °C</div></div>
        <div class="stat"><div class="k">Energia</div><div class="v" id="pGpuPwr">-- W</div></div>
        <div class="stat"><div class="k">VRAM Usada</div><div class="v" id="pVram">-- MB</div><div class="bar"><i id="bVram" style="width:0%"></i></div></div>
      </div>
    </div>
    <div class="card">
      <h2>🧠 AMD Ryzen 5 5500 (Live)</h2>
      <div class="stat-grid">
        <div class="stat"><div class="k">Clock Médio</div><div class="v" id="pCpuMhz">-- MHz</div></div>
        <div class="stat"><div class="k">Temp Tctl</div><div class="v" id="pCpuTemp">-- °C</div></div>
      </div>
    </div>
  </div>

  <!-- TWEAKS -->
  <div class="screen" id="scr-tweak">
    <div class="card">
      <h2>🎛️ Otimizador Ao Vivo (Sem Reiniciar!)</h2>
      <div class="row-toggle">
        <div>
          <div style="font-weight:800;font-size:14px">Corte de Névoa / Bloom (skip.txt)</div>
          <div style="font-size:11px;color:var(--muted)">Recarrega a cada 15 quadros no jogo</div>
        </div>
        <button class="btn cyan" style="width:auto;margin:0;padding:8px 14px" id="btnSkip" onclick="toggleSkip()">--</button>
      </div>
      <div class="row-toggle">
        <div>
          <div style="font-weight:800;font-size:14px">Turbo RX 590 (1400 MHz @ 150 W)</div>
          <div style="font-size:11px;color:var(--muted)">Via LACT em tempo real</div>
        </div>
        <button class="btn" style="width:auto;margin:0;padding:8px 14px" id="btnBoost" onclick="toggleBoost()">ATIVAR</button>
      </div>
      <div style="padding-top:12px">
        <div style="font-weight:800;font-size:13px;margin-bottom:8px">Distância de Árvores Ao Vivo (<span id="lblTree">36</span>m):</div>
        <div class="action-row" style="grid-template-columns:repeat(3,1fr)">
          <button class="btn dark" onclick="setTree(24)">24m (FPS+)</button>
          <button class="btn dark" onclick="setTree(36)">36m (Top)</button>
          <button class="btn dark" onclick="setTree(56)">56m (Longe)</button>
        </div>
      </div>
    </div>
  </div>

  <!-- MESSAGES -->
  <div class="screen" id="scr-msgs">
    <div class="card">
      <h2>💬 Central de Mensagens — Jason OS</h2>
      <div id="msgList"></div>
    </div>
  </div>
</div>

<div class="dock">
  <button class="active" id="dk-home" onclick="openTab('home')"><span>🏠</span>Início</button>
  <button id="dk-snap" onclick="openTab('snap')"><span>📸</span>Fotos</button>
  <button id="dk-ctrl" onclick="openTab('ctrl')"><span>🎮</span>Jason</button>
  <button id="dk-perf" onclick="openTab('perf')"><span>⚡</span>GPU</button>
  <button id="dk-tweak" onclick="openTab('tweak')"><span>🎛️</span>Turbo</button>
</div>

<script>
let lastState = null;
let mirrorOn = false;
let mirrorMode = 'right';
let mirrorTimer = null;

function toast(msg) {
  const el = document.getElementById('toast');
  el.textContent = msg;
  el.style.display = 'block';
  clearTimeout(window._t);
  window._t = setTimeout(() => el.style.display = 'none', 2200);
}

function openTab(name) {
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.querySelectorAll('.dock button').forEach(b => b.classList.remove('active'));
  const sc = document.getElementById('scr-' + name);
  if (sc) sc.classList.add('active');
  const dk = document.getElementById('dk-' + name);
  if (dk) dk.classList.add('active');
  if (name === 'snap') loadPhotos();
  if (name !== 'ctrl' && mirrorOn) {
    // Pause streaming automatically when leaving Jason tab to keep 0% CPU
    setMirrorState(false);
  }
}

function setMirrorState(on) {
  mirrorOn = on;
  const btn = document.getElementById('btnMirror');
  const img = document.getElementById('mirrorImg');
  const ph = document.getElementById('mirrorPlaceholder');
  if (mirrorTimer) { clearTimeout(mirrorTimer); mirrorTimer = null; }
  if (mirrorOn) {
    btn.textContent = '⏸ PAUSAR';
    img.style.display = 'block';
    ph.style.display = 'none';
    pollMirror();
  } else {
    btn.textContent = '▶ LIGAR AO VIVO';
  }
}

function toggleMirror() {
  setMirrorState(!mirrorOn);
  toast(mirrorOn ? '📱 Espelho ao vivo LIGADO!' : '⏸ Espelho pausado');
}

function setMirrorMode(m) {
  mirrorMode = m;
  toast(m === 'right' ? 'Modo: Só Celular do Jason' : (m === 'wide' ? 'Modo: Canto Amplo' : 'Modo: Tela Cheia'));
  if (!mirrorOn) setMirrorState(true);
}

function pollMirror() {
  if (!mirrorOn) return;
  const img = document.getElementById('mirrorImg');
  const next = new Image();
  next.onload = () => {
    if (!mirrorOn) return;
    img.src = next.src;
    mirrorTimer = setTimeout(pollMirror, 240);
  };
  next.onerror = () => {
    if (!mirrorOn) return;
    mirrorTimer = setTimeout(pollMirror, 600);
  };
  next.src = `/api/phone_mirror?mode=${mirrorMode}&t=${Date.now()}`;
}

async function api(path, body) {
  const opts = body ? { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(body) } : {};
  const r = await fetch(path, opts);
  return await r.json();
}

async function refresh() {
  try {
    const d = await api('/api/status');
    lastState = d;
    document.getElementById('clock').textContent = d.time;
    const pill = document.getElementById('gamePill');
    const gs = document.getElementById('gameState');
    if (d.game_running) {
      pill.classList.remove('off'); gs.textContent = 'GTA VI AO VIVO';
    } else {
      pill.classList.add('off'); gs.textContent = 'AGUARDANDO JOGO';
    }
    document.getElementById('fpsNum').textContent = d.game_running ? (d.fps || '...') : '--';
    document.getElementById('hGpuClk').textContent = d.gpu.clock + ' MHz';
    document.getElementById('hGpuTemp').textContent = d.gpu.temp + ' °C';
    document.getElementById('hCpuTemp').textContent = (d.cpu.temp ?? '--') + ' °C';
    document.getElementById('hProfile').textContent = (d.profile || '').toUpperCase();

    document.getElementById('pGpuClk').textContent = d.gpu.clock + ' MHz';
    document.getElementById('pVramClk').textContent = d.gpu.vram_clock + ' MHz';
    document.getElementById('pGpuBusy').textContent = d.gpu.busy + '%';
    document.getElementById('bGpuBusy').style.width = d.gpu.busy + '%';
    document.getElementById('pGpuTemp').textContent = d.gpu.temp + ' °C (' + d.gpu.fan + '% fan)';
    document.getElementById('pGpuPwr').textContent = d.gpu.power + ' / ' + d.gpu.power_cap + ' W';
    document.getElementById('pVram').textContent = d.gpu.vram_used_mb + ' MB';
    document.getElementById('bVram').style.width = Math.min(100, Math.round(d.gpu.vram_used_mb * 100 / d.gpu.vram_total_mb)) + '%';
    document.getElementById('pCpuMhz').textContent = d.cpu.mhz + ' MHz';
    document.getElementById('pCpuTemp').textContent = (d.cpu.temp ?? '--') + ' °C';

    document.getElementById('btnSkip').textContent = d.tweaks.skip_haze ? 'LIGADO' : 'DESLIGADO';
    document.getElementById('btnBoost').textContent = d.tweaks.gpu_boost ? '1400 MHz ON' : 'ATIVAR TURBO';
    document.getElementById('lblTree').textContent = d.tweaks.tree_dist;

    if (d.goal) {
      const cur = Number(d.goal.atual || 0);
      const max = Math.max(1, Number(d.goal.meta || 2000));
      const pct = Math.min(100, Math.round((cur / max) * 1000) / 10);
      const fmt = v => 'R$ ' + v.toLocaleString('pt-BR', {minimumFractionDigits: 2, maximumFractionDigits: 2});
      document.getElementById('goalTitle').textContent = '🎮 ' + (d.goal.titulo || 'Ajude na GPU Nova');
      document.getElementById('goalNow').textContent = fmt(cur);
      document.getElementById('goalMax').textContent = fmt(max);
      document.getElementById('goalPct').textContent = Math.round(pct) + '%';
      document.getElementById('goalFill').style.width = pct + '%';
      if (d.goal.link_apoio) document.getElementById('goalLink').href = d.goal.link_apoio;
    }

    const ml = document.getElementById('msgList');
    ml.innerHTML = (d.events || []).map(e =>
      `<div class="msg-item"><div class="msg-top"><span>${e.sender}</span><span>${e.time}</span></div><div class="msg-body">${e.text}</div></div>`
    ).join('') || '<div style="color:var(--muted);font-size:13px">Sem mensagens ainda.</div>';
  } catch (e) {}
}

async function sendKey(k) {
  const r = await api('/api/key', { key: k });
  toast(r.ok ? r.msg : ('Erro: ' + r.msg));
}

async function snapNow() {
  toast('📸 Capturando GTA VI...');
  const r = await api('/api/snap', {});
  if (r.ok) {
    toast('✅ Foto salva na galeria!');
    openTab('snap');
    loadPhotos();
  } else {
    toast('Erro: ' + r.msg);
  }
}

async function loadPhotos() {
  const r = await api('/api/photos');
  const box = document.getElementById('photoList');
  if (!r.photos || !r.photos.length) {
    box.innerHTML = '<div style="color:var(--muted);font-size:13px">Nenhuma foto ainda. Toque em Capturar Foto acima!</div>';
    return;
  }
  box.innerHTML = r.photos.map(p =>
    `<div class="photo-item"><img src="${p.url}" loading="lazy"><div class="photo-meta"><span>${p.name} (${p.size_kb} KB)</span><a href="${p.url}" download="${p.name}">Baixar</a></div></div>`
  ).join('');
}

async function toggleSkip() {
  const next = !(lastState && lastState.tweaks.skip_haze);
  await api('/api/tweak', { skip_haze: next });
  toast(next ? 'Corte de névoa/bloom LIGADO ao vivo!' : 'Bloom padrão restaurado ao vivo!');
  refresh();
}

async function toggleBoost() {
  const next = !(lastState && lastState.tweaks.gpu_boost);
  await api('/api/tweak', { gpu_boost: next });
  toast(next ? 'RX 590 Turbo 1400 MHz ativado!' : 'RX 590 em modo Auto');
  refresh();
}

async function setTree(dist) {
  await api('/api/tweak', { tree_dist: dist });
  toast('Árvores ajustadas para ' + dist + 'm ao vivo!');
  refresh();
}

async function spCmd(cmd) {
  const r = await api('/api/spotify', { cmd });
  if (r && r.label) document.getElementById('spNow').textContent = '♫ ' + r.label;
  if (r && r.msg) toast(r.msg);
}

async function refreshSpotify() {
  try {
    const r = await api('/api/spotify');
    if (r && r.label) {
      const ico = r.status === 'Playing' ? '▶ ' : (r.status === 'Paused' ? '⏸ ' : '🎵 ');
      document.getElementById('spNow').textContent = ico + r.label;
    }
  } catch (e) {}
}

refresh();
refreshSpotify();
setInterval(refresh, 1500);
setInterval(refreshSpotify, 3000);
</script>
</body>
</html>
"""


class CompanionHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        return  # silent for 0% I/O overhead

    def _send_json(self, obj, code=200):
        raw = json.dumps(obj, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(raw)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(raw)

    def do_GET(self):
        parsed = urlparse(self.path)
        if parsed.path in ("/", "/index.html"):
            raw = HTML_UI.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(raw)))
            self.end_headers()
            self.wfile.write(raw)
        elif parsed.path == "/api/status":
            self._send_json(get_telemetry())
        elif parsed.path == "/api/spotify":
            try:
                import spotify_bridge
                st, lbl = spotify_bridge.get_now_playing()
                self._send_json({"ok": True, "status": st, "label": lbl})
            except Exception as e:
                self._send_json({"ok": False, "status": "OFF", "label": str(e)})
        elif parsed.path == "/api/photos":
            self._send_json({"photos": list_photos()})
        elif parsed.path == "/api/phone_mirror":
            qs = parse_qs(parsed.query)
            mode = (qs.get("mode") or ["right"])[0]
            dx = int((qs.get("dx") or ["0"])[0])
            dy = int((qs.get("dy") or ["0"])[0])
            jpg = capture_phone_mirror(mode=mode, dx=dx, dy=dy)
            if jpg:
                self.send_response(200)
                self.send_header("Content-Type", "image/jpeg")
                self.send_header("Content-Length", str(len(jpg)))
                self.send_header("Cache-Control", "no-store")
                self.end_headers()
                self.wfile.write(jpg)
            else:
                self.send_error(503)
        elif parsed.path.startswith("/photos/"):
            name = os.path.basename(parsed.path[len("/photos/"):])
            fp = PHOTOS_DIR / name
            if fp.exists() and fp.is_file():
                raw = fp.read_bytes()
                ctype = "image/png" if fp.suffix.lower() == ".png" else "image/jpeg"
                self.send_response(200)
                self.send_header("Content-Type", ctype)
                self.send_header("Content-Length", str(len(raw)))
                self.end_headers()
                self.wfile.write(raw)
            else:
                self.send_error(404)
        else:
            self.send_error(404)

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0") or "0")
        body = self.rfile.read(min(length, 65536)) if length > 0 else b"{}"
        try:
            data = json.loads(body.decode("utf-8", "ignore"))
        except Exception:
            data = {}

        if self.path == "/api/key":
            ok, msg = send_game_key(data.get("key", ""))
            self._send_json({"ok": ok, "msg": msg})
        elif self.path == "/api/snap":
            ok, msg = take_snapmatic()
            self._send_json({"ok": ok, "msg": msg})
        elif self.path == "/api/spotify":
            try:
                import spotify_bridge
                cmd = str(data.get("cmd", "playpause"))
                ok, raw = spotify_bridge.execute_media_cmd(cmd)
                st, lbl = (raw.split("|", 1) + [""])[:2] if "|" in raw else ("OK", raw)
                self._send_json({"ok": ok, "status": st, "label": lbl, "msg": lbl})
            except Exception as e:
                self._send_json({"ok": False, "msg": str(e)})
        elif self.path == "/api/ingame_msg":
            sender = str(data.get("sender", "GTA VI")).strip()[:40] or "GTA VI"
            text = str(data.get("text", "")).strip()[:280]
            if text:
                add_event(sender, text, "sms")
            self._send_json({"ok": True})
        elif self.path == "/api/shutdown":
            self._send_json({"ok": True})
            threading.Thread(target=lambda: (time.sleep(0.1), os._exit(0)), daemon=True).start()
        elif self.path == "/api/tweak":
            if "skip_haze" in data:
                SKIP_FILE.write_text(SKIP_SHADERS_CONTENT if data["skip_haze"] else SKIP_EMPTY_CONTENT, encoding="utf-8")
                add_event("Otimizador", f"skip.txt {'ATIVADO' if data['skip_haze'] else 'DESATIVADO'} ao vivo", "tweak")
            if "tree_dist" in data:
                val = max(16, min(96, int(data["tree_dist"])))
                txt = VISUAL_FILE.read_text(errors="ignore")
                txt = re.sub(r"(imposter\.trees\.verticalsplit\.maxdistance\s+)\d+", rf"\g<1>{val}", txt)
                VISUAL_FILE.write_text(txt, encoding="utf-8")
                add_event("Otimizador", f"Distancia de arvores ajustada para {val}m ao vivo", "tweak")
            if "gpu_boost" in data:
                set_gpu_boost(bool(data["gpu_boost"]))
            self._send_json({"ok": True})
        else:
            self.send_error(404)


class ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def seed_gallery():
    PHOTOS_DIR.mkdir(parents=True, exist_ok=True)
    if not any(PHOTOS_DIR.iterdir()):
        src = Path.home() / "Downloads" / "Gamer-Bunker-BR-Release" / "github-repo" / "assets"
        for fn in ("v52-1-mulher-mandy.jpg", "v52-5-mod-spotify.jpg"):
            p = src / fn
            if p.exists():
                shutil.copy2(p, PHOTOS_DIR / fn)


def generate_qr(url: str):
    BASE_DIR.mkdir(parents=True, exist_ok=True)
    if shutil.which("qrencode"):
        subprocess.run(["qrencode", "-o", str(QR_IMG_PATH), "-s", "8", "-m", "2", url], check=False)


def main():
    seed_gallery()
    ip = get_lan_ip()
    url = f"http://{ip}:{PORT}"
    generate_qr(url)
    add_event("Jason OS", f"Celular Companion ativo em {url}!", "info")
    add_event("Gamer Bunker BR", "Aponte a camera do celular para o QR Code na mesma rede Wi-Fi.", "info")
    print(f"GAMER_BUNKER_PHONE_URL={url}", flush=True)
    srv = ThreadedHTTPServer(("0.0.0.0", PORT), CompanionHandler)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
