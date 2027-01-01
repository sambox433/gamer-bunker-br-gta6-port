#!/usr/bin/env python3
"""
Gamer Bunker BR — Lite Engine Launcher
Launcher nativo ultraleve em GTK3 (via ctypes, 0% CPU/RAM durante o jogo).
Inclui Auto-Boost LACT integrado, perfis calibrados para Polaris + Ryzen e zero recompilacao de shaders.
"""

import ctypes
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tarfile
import tempfile
import threading
import time
import urllib.request
from pathlib import Path

APP_VERSION = "v5.4"
GITHUB_RELEASE_API = "https://api.github.com/repos/sambox433/gamer-bunker-br-gta6-port/releases/latest"

ENGINE_ROOT = Path.home() / ".local" / "share" / "AconteseAMDLegacy" / "app"
CFG_DIR = ENGINE_ROOT / "AconteseAMDLegacy"
TOML_PATH = CFG_DIR / "AconteseAMDLegacy-linux.toml"
SETTINGS_PATH = CFG_DIR / "data" / "7952987A" / "settings.ini"
MENU_STYLE_PATH = CFG_DIR / "data" / "7952987A" / "menu_style.ini"
ENV_PATH = CFG_DIR / "rx580_env.txt"
TC_PATH = CFG_DIR / "tc_o2a.txt"
VISUAL_PATH = CFG_DIR / "visual_1c.txt"
LOG_PATH = CFG_DIR / "logs" / "play.log"
SAVES_PATH = CFG_DIR / "data" / "7952987A" / "saves"
GAME_DIR = Path("__GAME_DIR__")
DRIVER_MARK = Path.home() / ".local" / "share" / "AconteseAMDLegacy" / "driver" / "em_uso.txt"
BACKEND_BIN = ENGINE_ROOT / "AconteseAMDLegacy-linux"
SPLASH_IMG = GAME_DIR / "xbs_splash.png"
ICON_PATH = Path.home() / ".local" / "share" / "BunkerBRLauncher" / "bunker-br-icon.svg"
QR_PATH = Path.home() / ".local" / "share" / "BunkerBRLauncher" / "youtube-qr.png"
YOUTUBE_URL = "https://www.youtube.com/@GAMER-BUNKER-BR"
STATE_PATH = Path.home() / ".local" / "share" / "BunkerBRLauncher" / "state.json"
LACT_SOCK = "/run/lactd.sock"
GPU_ID = "1002:6FDF-1002:0B31-0000:01:00.0"

PROFILES = {
    "fluido": {
        "name": "GAMER BUNKER PRO (Nítido + Streaming Turbo)",
        "badge": "RECOMENDADO",
        "desc": "1920×1080 + DittoSR Performance Nítido (0.72 + AF 4×) + DirectStorage 128 MB + Horizonte Completo (Zero Pop-in)",
        "resolution": "1920x1080",
        "upscaler": "dittosr",
        "upscaler_mode": "performance",
        "upscaler_sharpening": "off",
        "rcas": "0.32",
        "frame_generation": "off",
        "frame_generator": "mvfg",
        "exposure": 0.50,
        "small_cull": "1",
        "object_detail": "0.75",
        "grass_lod": "0.5",
        "traffic": "0.25",
        "crowd": "0.25",
        "tex_upgrades": "40",
        "tex_dist_close": False,
        "tc": {
            "dir_shadow_num_cascades": "2",
            "dir_shadow_distance_multiplier": "0.55",
            "reflection_probe_view_distance": "0.35",
            "reflection_range": ("15", "40"),
            "lod_mult_hd": "0.75",
            "lod_mult_orphanhd": "0.65",
            "lod_mult_lod": "0.55",
            "lod_mult_environment_hd": "0.50",
            "lod_mult_environment_lod": "0.55",
            "lod_mult_prop": "0.55",
            "lod_mult_grass": "0.30",
            "lod_mult_vehicle": "0.85",
            "lod_mult_batch_lod": "0.55",
            "tree_imposter_dist_scale": "0.55",
        },
    },
    "bruto": {
        "name": "GAMER BUNKER 30+ BRUTO (Sem FG)",
        "badge": "30–38 NATIVO",
        "desc": "1664×936 + DittoSR Performance Nítido (0.72 + AF 4×) + DirectStorage 128 MB + Horizonte Completo",
        "resolution": "1664x936",
        "upscaler": "dittosr",
        "upscaler_mode": "performance",
        "upscaler_sharpening": "off",
        "rcas": "0.32",
        "frame_generation": "off",
        "frame_generator": "mvfg",
        "exposure": 0.50,
        "small_cull": "1",
        "object_detail": "0.5",
        "grass_lod": "0.25",
        "traffic": "0.20",
        "crowd": "0.20",
        "tex_upgrades": "40",
        "tex_dist_close": False,
        "tc": {
            "dir_shadow_num_cascades": "1",
            "dir_shadow_distance_multiplier": "0.24",
            "reflection_probe_view_distance": "0.35",
            "reflection_range": ("15", "40"),
            "lod_mult_hd": "0.70",
            "lod_mult_orphanhd": "0.55",
            "lod_mult_lod": "0.48",
            "lod_mult_environment_hd": "0.45",
            "lod_mult_environment_lod": "0.48",
            "lod_mult_prop": "0.45",
            "lod_mult_grass": "0.25",
            "lod_mult_vehicle": "0.75",
            "lod_mult_batch_lod": "0.48",
            "tree_imposter_dist_scale": "0.48",
        },
    },
    "realismo": {
        "name": "GAMER BUNKER REALISMO (1080p Balanced)",
        "badge": "VISUAL TOP",
        "desc": "1920×1080 + DittoSR Balanced Nítido (1120×624 + AF 4×) + DirectStorage 128 MB + Horizonte Completo",
        "resolution": "1920x1080",
        "upscaler": "dittosr",
        "upscaler_mode": "balanced",
        "upscaler_sharpening": "off",
        "rcas": "0.30",
        "frame_generation": "off",
        "frame_generator": "mvfg",
        "exposure": 0.50,
        "small_cull": "1",
        "object_detail": "0.75",
        "grass_lod": "0.5",
        "traffic": "0.30",
        "crowd": "0.30",
        "tex_upgrades": "40",
        "tex_dist_close": False,
        "tc": {
            "dir_shadow_num_cascades": "2",
            "dir_shadow_distance_multiplier": "0.65",
            "reflection_probe_view_distance": "0.35",
            "reflection_range": ("15", "40"),
            "lod_mult_hd": "0.80",
            "lod_mult_orphanhd": "0.70",
            "lod_mult_lod": "0.60",
            "lod_mult_environment_hd": "0.55",
            "lod_mult_environment_lod": "0.60",
            "lod_mult_prop": "0.60",
            "lod_mult_grass": "0.35",
            "lod_mult_vehicle": "0.90",
            "lod_mult_batch_lod": "0.60",
            "tree_imposter_dist_scale": "0.60",
        },
    },
}


def lact_req(obj):
    try:
        s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        s.settimeout(2.0)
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


def set_gpu_mode(mode="high"):
    """mode='high' libera 145W + 1340 MHz @ 1150 mV (100% estavel na RX 590 GME 2048SP, sem ring gfx timeout); mode='auto' devolve economia."""
    if not Path(LACT_SOCK).exists():
        return False
    if mode == "high":
        for cmd in (
            {"command": "set_power_cap", "args": {"id": GPU_ID, "cap": 145.0}},
            {"command": "set_clocks_value", "args": {"id": GPU_ID, "command": {"type": "max_voltage", "value": 1150}}},
            {"command": "set_clocks_value", "args": {"id": GPU_ID, "command": {"type": "max_core_clock", "value": 1340}}},
        ):
            r0 = lact_req(cmd)
            if r0 and r0.get("status") == "ok":
                lact_req({"command": "confirm_pending_config", "args": {"command": "confirm"}})
    r = lact_req({"command": "set_performance_level", "args": {"id": GPU_ID, "performance_level": mode}})
    if r and r.get("status") == "ok":
        lact_req({"command": "confirm_pending_config", "args": {"command": "confirm"}})
        return True
    return False


def _normalize_game_dir(candidate):
    if not candidate:
        return None
    raw = str(candidate).strip().strip('"').strip("'").rstrip("/")
    if not raw or raw == "__GAME_DIR__":
        return None
    p = Path(raw).expanduser()
    if p.is_file() and p.name.lower() == "game_scarlett_master.exe":
        return p.parent
    if (p / "game_scarlett_master.exe").is_file():
        return p
    if (p / "Game" / "game_scarlett_master.exe").is_file():
        return p / "Game"
    return None


def _read_toml_game_dir():
    try:
        if TOML_PATH.exists():
            txt = TOML_PATH.read_text(encoding="utf-8", errors="ignore")
            m = re.search(r'^\s*game_dir\s*=\s*["\']([^"\']*)["\']', txt, flags=re.M)
            if m:
                return m.group(1)
    except Exception:
        pass
    return ""


def _write_toml_game_dir(path_obj):
    try:
        if TOML_PATH.exists():
            txt = TOML_PATH.read_text(encoding="utf-8", errors="ignore")
            val = json.dumps(str(path_obj))
            if re.search(r'^\s*game_dir\s*=', txt, flags=re.M):
                txt = re.sub(r'^(\s*game_dir\s*=\s*).*$', lambda m: f"{m.group(1)}{val}", txt, count=1, flags=re.M)
            else:
                txt = f"game_dir = {val}\n" + txt
            TOML_PATH.write_text(txt, encoding="utf-8")
    except Exception:
        pass


def _scan_common_game_dirs():
    home = Path.home()
    user = os.environ.get("USER") or home.name
    roots = [
        home / "Games", home / "Jogos", home / "Downloads",
        home / "Desktop", home / "Área de trabalho",
        Path("/mnt"), Path("/media") / user, Path("/run/media") / user,
    ]
    for root in roots:
        if not root.is_dir():
            continue
        norm = _normalize_game_dir(root)
        if norm is not None:
            return norm
        try:
            for d1 in root.iterdir():
                if not d1.is_dir():
                    continue
                norm = _normalize_game_dir(d1)
                if norm is not None:
                    return norm
                try:
                    for d2 in d1.iterdir():
                        if not d2.is_dir():
                            continue
                        norm = _normalize_game_dir(d2)
                        if norm is not None:
                            return norm
                except Exception:
                    pass
        except Exception:
            pass
    return None


def resolve_game_dir(state=None, discover=True):
    global GAME_DIR, SPLASH_IMG
    candidates = []
    if state and state.get("game_dir"):
        candidates.append(state.get("game_dir"))
    candidates.append(str(GAME_DIR))
    candidates.append(_read_toml_game_dir())

    for cand in candidates:
        norm = _normalize_game_dir(cand)
        if norm is not None:
            GAME_DIR = norm
            SPLASH_IMG = GAME_DIR / "xbs_splash.png"
            if state is not None:
                state["game_dir"] = str(GAME_DIR)
            return GAME_DIR

    # Auto-descoberta facil em pastas comuns do Linux
    if discover:
        found = _scan_common_game_dirs()
        if found is not None:
            GAME_DIR = found
            SPLASH_IMG = GAME_DIR / "xbs_splash.png"
            if state is not None:
                state["game_dir"] = str(GAME_DIR)
            _write_toml_game_dir(found)
            return GAME_DIR

    # Fallback: keep configured GAME_DIR if not placeholder
    if str(GAME_DIR) == "__GAME_DIR__":
        if state and state.get("game_dir") and str(state.get("game_dir")) != "__GAME_DIR__":
            GAME_DIR = Path(str(state["game_dir"]))
        else:
            t_gd = _read_toml_game_dir()
            if t_gd and t_gd != "__GAME_DIR__":
                GAME_DIR = Path(t_gd)
    SPLASH_IMG = GAME_DIR / "xbs_splash.png"
    return GAME_DIR


def load_state(discover_game=True):
    default = {
        "profile": "fluido",
        "applied_profile": "",
        "fg_override": "auto",
        "fps_bar": "140",
        "close_on_play": True,
        "game_dir": "",
    }
    try:
        if STATE_PATH.exists():
            data = json.loads(STATE_PATH.read_text(encoding="utf-8"))
            default.update(data)
    except Exception:
        pass
    resolve_game_dir(default, discover=discover_game)
    return default


def sync_ingame_settings_to_toml():
    """Sincroniza todas as alteracoes salvas dentro do jogo (settings.ini) de volta para o TOML,
    garantindo que o motor nao sobrescreva as configuracoes graficas personalizadas ao reabrir."""
    if not SETTINGS_PATH.exists() or not TOML_PATH.exists():
        return False
    try:
        pic = {}
        untested = {}
        section = ""
        for raw in SETTINGS_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
            line = raw.strip()
            if not line or line.startswith(";") or line.startswith("#"):
                continue
            if line.startswith("[") and line.endswith("]"):
                section = line[1:-1].strip().lower()
                continue
            if "=" in line:
                k, v = line.split("=", 1)
                k = k.strip()
                v = v.strip()
                if section == "picture":
                    pic[k] = v
                elif section == "untested":
                    untested[k] = v

        bool_keys = {"nvapi_cvv", "first_person", "hdr"}
        int_keys = {"hdr_max_nits", "hdr_paper_white"}
        float_keys = {"exposure"}
        str_keys = {
            "language", "resolution", "frame_rate", "sync_interval", "upscaler",
            "scaling_mode", "upscaler_mode", "upscaler_sharpening", "taa",
            "texture_detail", "frame_generation", "frame_generator", "reflex",
            "motion_blur", "motion_blur_limit", "motion_blur_scale", "gamma",
            "hud_placement", "hud_scale",
        }

        toml_updates = {"advisor": "false"}
        for k, v in pic.items():
            vl = v.lower()
            if k in bool_keys:
                toml_updates[k] = "true" if vl in ("on", "true", "1", "yes") else "false"
            elif k in int_keys:
                try:
                    toml_updates[k] = str(int(float(v)))
                except ValueError:
                    pass
            elif k in float_keys:
                try:
                    toml_updates[k] = f"{float(v):.2f}"
                except ValueError:
                    pass
            elif k in str_keys:
                safe_v = v.replace("\\", "\\\\").replace('"', '\\"')
                toml_updates[k] = f'"{safe_v}"'

        new_lines = []
        seen = set()
        for line in TOML_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip()
            if s.startswith("extra."):
                continue
            if s and not s.startswith("#") and "=" in s:
                k = s.split("=", 1)[0].strip()
                if k in toml_updates:
                    new_lines.append(f"{k} = {toml_updates[k]}")
                    seen.add(k)
                    continue
            new_lines.append(line)

        for k, v in toml_updates.items():
            if k not in seen:
                new_lines.append(f"{k} = {v}")

        for k in sorted(untested.keys()):
            safe_v = untested[k].replace("\\", "\\\\").replace('"', '\\"')
            new_lines.append(f'extra.{k} = "{safe_v}"')

        TOML_PATH.write_text("\n".join(new_lines) + "\n", encoding="utf-8")
        return True
    except Exception:
        return False


def update_quick_options(fg_override=None, fps_bar=None, profile="fluido"):
    """Atualiza apenas Frame Gen ou Barra de FPS sem apagar outras configuracoes salvas no jogo."""
    if fg_override is not None:
        p = PROFILES.get(profile, PROFILES["fluido"])
        fg = fg_override if fg_override in ("2x", "off") else p["frame_generation"]
        if SETTINGS_PATH.exists():
            txt = SETTINGS_PATH.read_text(encoding="utf-8", errors="ignore")
            txt = re.sub(r"(?m)^(\s*frame_generation\s*=\s*).*$", rf"\g<1>{fg}", txt)
            SETTINGS_PATH.write_text(txt, encoding="utf-8")
        if TOML_PATH.exists():
            txt = TOML_PATH.read_text(encoding="utf-8", errors="ignore")
            txt = re.sub(r'(?m)^(\s*frame_generation\s*=\s*).*$', rf'\g<1>"{fg}"', txt)
            TOML_PATH.write_text(txt, encoding="utf-8")

    if fps_bar is not None:
        overlay_on = fps_bar != "off"
        panel_scale = "140" if fps_bar == "140" else "100"
        if TOML_PATH.exists():
            txt = TOML_PATH.read_text(encoding="utf-8", errors="ignore")
            txt = re.sub(r"(?m)^(\s*perf_overlay\s*=\s*).*$", rf"\g<1>{'true' if overlay_on else 'false'}", txt)
            TOML_PATH.write_text(txt, encoding="utf-8")
        if MENU_STYLE_PATH.exists():
            txt = MENU_STYLE_PATH.read_text(encoding="utf-8", errors="ignore")
            txt = re.sub(r"(?m)^(\s*panel_scale\s*=\s*).*$", rf"\g<1>{panel_scale}", txt)
            txt = re.sub(r"(?m)^(\s*perf_overlay\s*=\s*).*$", rf"\g<1>{'mini' if overlay_on else 'off'}", txt)
            MENU_STYLE_PATH.write_text(txt, encoding="utf-8")
        if ENV_PATH.exists():
            txt = ENV_PATH.read_text(encoding="utf-8", errors="ignore")
            txt = re.sub(r"(?m)^(\s*LARP_PERF_OVERLAY=).*$", rf"\g<1>{'mini' if overlay_on else 'off'}", txt)
            txt = re.sub(r"(?m)^(\s*LARP_PANEL_SCALE=).*$", rf"\g<1>{panel_scale}", txt)
            ENV_PATH.write_text(txt, encoding="utf-8")


def save_state(state):
    STATE_PATH.parent.mkdir(parents=True, exist_ok=True)
    STATE_PATH.write_text(json.dumps(state, indent=2), encoding="utf-8")


def read_hw_info():
    cpu = "AMD Ryzen 5 5500"
    try:
        for line in Path("/proc/cpuinfo").read_text(errors="ignore").splitlines():
            if line.startswith("model name"):
                cpu = line.split(":", 1)[1].strip()
                break
    except Exception:
        pass

    sclk = "?"
    vram_gb = "8 GB"
    temp = ""
    try:
        d = Path("/sys/class/drm/card1/device")
        if (d / "pp_dpm_sclk").exists():
            lines = (d / "pp_dpm_sclk").read_text().strip().splitlines()
            if lines:
                sclk = lines[-1].split(":", 1)[1].replace("*", "").strip()
        if (d / "mem_info_vram_total").exists():
            total = int((d / "mem_info_vram_total").read_text().strip())
            vram_gb = f"{total // (1024**3)} GB"
        for h in d.glob("hwmon/hwmon*/temp1_input"):
            t = int(h.read_text().strip()) // 1000
            temp = f" • {t}°C"
            break
    except Exception:
        pass

    ram_gb = "16 GB"
    try:
        for line in Path("/proc/meminfo").read_text().splitlines():
            if line.startswith("MemTotal:"):
                kb = int(line.split()[1])
                ram_gb = f"{round(kb / 1024 / 1024)} GB RAM"
                break
    except Exception:
        pass

    return f"GPU: RX 590 GME ({vram_gb} • {sclk}{temp})  |  CPU: {cpu}  |  {ram_gb}  |  RADV 26.3.3"


def read_last_fps():
    try:
        if not LOG_PATH.exists():
            return "Motor Gamer Bunker BR pronto • Cache de shaders preservado"
        txt = LOG_PATH.read_text(errors="ignore")[-120000:]
        fps_m = re.findall(r"(\d+\.\d+) fps, (\d+\.\d+) ms/frame.*?, (\d+) draws/frame", txt)
        gp = [x for x in fps_m if int(x[2]) >= 500]
        fg = re.findall(r"frame generation shown: (\d+\.\d+) pictures/s", txt)
        if fg and gp:
            return f"Última sessão: {float(gp[-1][0]):.1f} FPS bruto  •  {float(fg[-1]):.1f} FPS com FSR FG ({gp[-1][2]} draws)"
        if gp:
            vals = [float(x[0]) for x in gp[-20:]]
            return f"Última sessão: {vals[-1]:.1f} FPS bruto (média {sum(vals)/len(vals):.1f} FPS • {gp[-1][2]} draws)"
    except Exception:
        pass
    return "Motor Gamer Bunker BR pronto • Cache de shaders preservado"


def apply_profile_files(state, discover_game=True):
    resolve_game_dir(state, discover=discover_game)
    for path in (TOML_PATH, SETTINGS_PATH, MENU_STYLE_PATH, ENV_PATH, TC_PATH, VISUAL_PATH):
        path.parent.mkdir(parents=True, exist_ok=True)
    p = PROFILES.get(state["profile"], PROFILES["fluido"])
    fg = p["frame_generation"]
    if state.get("fg_override") in ("2x", "off"):
        fg = state["fg_override"]

    fps_bar = state.get("fps_bar", "140")
    overlay_on = fps_bar != "off"
    panel_scale = "140" if fps_bar == "140" else "100"

    extra_tex_toml = (
        'extra.texture_distance_buildings = "0.5"\n'
        'extra.texture_distance_objects = "0.5"\n'
        'extra.texture_distance_high_mat = "0.5"\n'
        'extra.texture_distance_medium_mat = "0.5"\n'
        'extra.texture_distance_low_mat = "0.5"\n'
        'extra.texture_distance_hd_models = "0.75"\n'
        'extra.texture_distance_lone_hd = "0.5"\n'
        if p.get("tex_dist_close") else ""
    )
    extra_tex_ini = (
        "texture_distance_buildings = 0.5\n"
        "texture_distance_objects = 0.5\n"
        "texture_distance_high_mat = 0.5\n"
        "texture_distance_medium_mat = 0.5\n"
        "texture_distance_low_mat = 0.5\n"
        "texture_distance_hd_models = 0.75\n"
        "texture_distance_lone_hd = 0.5\n"
        if p.get("tex_dist_close") else ""
    )

    toml_text = f"""# Gamer Bunker BR - configuracao otimizada
game_dir = "{GAME_DIR}"
engine = "engine/larp.exe"
engine_channel = "auto"
data_dir = "data"
cache_dir = "cache"
logs_dir = "logs"
capa = ""
wizard_done = true
aviso_visto = "0.4.1"
modo_avancado = false
idioma = "pt-BR"
language = "pt-BR"
perfil = "custom"
correcoes = true
segunda_sombra = false
mod_menu = false
radv = false
driver_ajustado = "auto"
fila_paralela = true
console = "series-s"
stream_budget = "2800"
card_budget = "default"
resolution = "{p['resolution']}"
display_mode = "borderless"
stretch = true
frame_rate = "30"
sync_interval = "default"
upscaler = "{p['upscaler']}"
upscaler_mode = "{p['upscaler_mode']}"
scaling_mode = "default"
upscaler_sharpening = "{p['upscaler_sharpening']}"
taa = "default"
frame_generation = "{fg}"
frame_generator = "{p['frame_generator']}"
fg_backend = "streamline"
fg_hudless = true
reflex = "off"
texture_detail = "2 levels down"
mfg_unlocker = false
mfg_sha256 = ""
hdr = false
hdr_max_nits = 0
hdr_paper_white = 150
exposure = {p['exposure']:.2f}
gamma = "default"
motion_blur = "off"
motion_blur_limit = "default"
motion_blur_scale = "default"
hud_placement = "default"
hud_scale = "default"
perf_overlay = {'true' if overlay_on else 'false'}
advisor = false
menu_style = "new"
menu_see = "20"
menu_text = "small"
pipeline_wait_ms = 20
nvapi_cvv = false
neural_plugin_path = ""
controls = "auto"
prompts = "auto"
mouse_camera = "stick"
mouse_sens = 1.00
mouse_invert_y = false
wheel_invert = false
map_mouse = true
keyboard_driving = false
vehicle_auto_center = "1"
first_person = false
ds_triggers = true
ds_trigger_rumble = false
ds_lightbar = "default"
skip_intro = true
skip_bink = "0"
telemetry_enabled = true
dred_enabled = false
disable_watchdog = false
preload_threads = "8"
sim_vram_mb = 0
leave_out = ""
extra.alpha_transmission = "low"
extra.bvh_quality = "low"
extra.decal_quality = "medium"
extra.decoration_texture_shift = "0"
extra.deepsurface_quality = "medium"
extra.directional_screen_space_shadow_quality = "0"
extra.directional_shadow_quality = "low"
extra.fur_display_quality = "low"
extra.global_illumination_quality = "low"
extra.graphics_quality_preset = "0"
extra.grass_lod = "{p['grass_lod']}"
extra.hair_gpu_memory_budget = "low"
extra.hair_simulation_quality = "low"
extra.imposter_quality = "low"
extra.lens_flares_screen_res_div_exponent = "2"
extra.lighting_quality = "medium"
extra.local_shadow_quality = "low"
extra.map_msaa = "off"
extra.mirror_quality = "medium"
extra.object_detail_distance = "{p['object_detail']}"
extra.particle_quality = "medium"
extra.people_props_texture_limit = "high"
extra.people_texture_limit = "high"
extra.pom_quality = "medium"
extra.reflection_quality = "low"
extra.rt_directional_shadows = "low"
extra.rt_dynamic_shadows = "off"
extra.rt_local_shadows = "low"
extra.rt_lod_light_shadows = "off"
extra.shadow_alpha_shadow_quality = "low"
extra.shadow_alpha_tinted_shadows = "off"
extra.shadow_grass_shadows = "low"
extra.shadow_long_shadows = "off"
extra.shadow_particle_shadows = "off"
extra.shadow_soft_shadows = "low"
extra.small_cull_threshold = "{p['small_cull']}"
extra.ssro_sample_count = "default"
extra.subsurface_scatter_quality = "medium"
extra.tessellation = "low"
extra.texture_distance_distant = "1"
extra.texture_distance_far_1 = "1"
extra.texture_distance_far_2 = "2"
extra.texture_distance_far_3 = "4"
extra.texture_distance_far_4 = "8"
{extra_tex_toml}extra.texture_quality = "medium"
extra.texture_streaming_quality = "medium"
extra.texture_upgrades_a_frame = "{p.get('tex_upgrades', '5')}"
extra.timecycle_quality = "low"
extra.tree_quality = "low"
extra.tree_tessellation_enabled = "off"
extra.vehicle_hd_count = "0"
extra.vehicle_texture_limit = "high"
extra.volumetrics_lighting_quality = "low"
extra.volumetrics_quality = "low"
extra.volumetrics_raymarch_resolution_unclamped = "off"
extra.water_lighting_quality = "low"
extra.water_quality = "medium"
extra.water_reflection_res_x = "512"
extra.water_reflection_res_y = "256"
extra.water_reflection_ssr = "off"
extra.water_simulation_quality = "medium"
extra.water_surface_wave_sim_quality = "medium"
extra.water_tessellation_quality = "low"
extra.weapon_texture_limit = "high"
extra.world_height_shadow_quality = "0"
"""
    TOML_PATH.write_text(toml_text, encoding="utf-8")

    settings_text = f"""; Configuracoes sincronizadas pelo Gamer Bunker BR
[picture]
language = pt-BR
resolution = {p['resolution']}
frame_rate = 60
sync_interval = default
upscaler = {p['upscaler']}
scaling_mode = default
upscaler_mode = {p['upscaler_mode']}
upscaler_sharpening = {p['upscaler_sharpening']}
taa = default
texture_detail = 2 levels down
frame_generation = {fg}
frame_generator = {p['frame_generator']}
reflex = off
motion_blur = off
motion_blur_limit = default
motion_blur_scale = default
gamma = default
exposure = +{p['exposure']:.2f}
hud_placement = default
hud_scale = default
nvapi_cvv = off
first_person = off
[untested]
global_illumination_quality = low
lighting_quality = medium
directional_shadow_quality = low
local_shadow_quality = low
shadow_soft_shadows = low
reflection_quality = low
mirror_quality = medium
rt_directional_shadows = low
rt_local_shadows = low
rt_lod_light_shadows = off
rt_dynamic_shadows = off
bvh_quality = low
directional_screen_space_shadow_quality = 0
shadow_alpha_shadow_quality = low
shadow_alpha_tinted_shadows = off
shadow_grass_shadows = low
shadow_long_shadows = off
shadow_particle_shadows = off
ssro_sample_count = default
volumetrics_quality = low
volumetrics_lighting_quality = low
volumetrics_raymarch_resolution_unclamped = off
water_quality = medium
water_lighting_quality = low
water_reflection_res_x = 512
water_reflection_res_y = 256
water_reflection_ssr = off
water_simulation_quality = medium
water_surface_wave_sim_quality = medium
water_tessellation_quality = low
graphics_quality_preset = 0
particle_quality = medium
subsurface_scatter_quality = medium
alpha_transmission = low
tessellation = low
tree_quality = low
tree_tessellation_enabled = off
deepsurface_quality = medium
pom_quality = medium
decal_quality = medium
fur_display_quality = low
hair_simulation_quality = low
hair_gpu_memory_budget = low
vehicle_hd_count = 0
timecycle_quality = low
map_msaa = off
texture_quality = medium
texture_streaming_quality = medium
decoration_texture_shift = 0
people_texture_limit = high
people_props_texture_limit = high
vehicle_texture_limit = high
weapon_texture_limit = high
object_detail_distance = {p['object_detail']}
grass_lod = {p['grass_lod']}
imposter_quality = low
small_cull_threshold = {p['small_cull']}
world_height_shadow_quality = 0
lens_flares_screen_res_div_exponent = 2
texture_upgrades_a_frame = {p.get('tex_upgrades', '40')}
texture_distance_distant = 1
texture_distance_far_1 = 1
texture_distance_far_2 = 2
texture_distance_far_3 = 4
texture_distance_far_4 = 8
{extra_tex_ini}"""
    SETTINGS_PATH.write_text(settings_text, encoding="utf-8")

    menu_text = f"""console = series-s
display_mode = borderless
ds_triggers = 1
panel_corner = top-left
panel_opacity = 50
panel_scale = {panel_scale}
panel_small_detail = on
perf_overlay = {'mini' if overlay_on else 'off'}
stream_budget = 3200
stretch = 1
style = new
"""
    MENU_STYLE_PATH.write_text(menu_text, encoding="utf-8")

    tc = p["tc"]
    cascades = tc.get("dir_shadow_num_cascades", "2")
    r_start, r_end = tc.get("reflection_range", ("15", "40"))
    # Sem cortes em SLOD1..4 / terrain / batch_slod: o horizonte da cidade fica 100% carregado ao dirigir rapido!
    tc_text = f"""dir_shadow_num_cascades {cascades}
dir_shadow_distance_multiplier {tc['dir_shadow_distance_multiplier']}
dir_shadow_use_low_resolution 1
light_shadow_highest_drawable_lod 2
water_rendering_low_quality 1
reflection_occlusion_enabled 1
reflection_probe_view_distance {tc['reflection_probe_view_distance']}
reflection_lod_range_start {r_start}
reflection_lod_range_end {r_end}
lod_mult_hd {tc['lod_mult_hd']}
lod_mult_orphanhd {tc['lod_mult_orphanhd']}
lod_mult_lod {tc.get('lod_mult_lod', '0.55')}
lod_mult_environment_hd {tc['lod_mult_environment_hd']}
lod_mult_environment_lod {tc.get('lod_mult_environment_lod', '0.55')}
lod_mult_prop {tc['lod_mult_prop']}
lod_mult_grass {tc['lod_mult_grass']}
lod_mult_vehicle {tc['lod_mult_vehicle']}
lod_mult_batch_lod {tc.get('lod_mult_batch_lod', '0.55')}
tree_imposter_dist_scale {tc['tree_imposter_dist_scale']}
hair_quality 1
"""
    TC_PATH.write_text(tc_text, encoding="utf-8")

    VISUAL_PATH.write_text(
        f"cascadeshadows.maxCascades {cascades}\n"
        "screenshadownear.numsamplesmin 8\n"
        "screenshadownear.numsamplesmax 8\n"
        "screenshadowfar.numsamplesmin 8\n"
        "screenshadowfar.numsamplesmax 8\n"
        "worldheightshadow.numsamplesmax 4\n"
        "imposter.trees.verticalsplit.maxdistance 56\n"
        "misc.fog.precision 0.60\n"
        "misc.fog.precision_low 0.40\n",
        encoding="utf-8",
    )

    env_lines = ENV_PATH.read_text(encoding="utf-8").splitlines() if ENV_PATH.exists() else []
    # Remove flags experimentais que causam ring gfx timeout, stalls (25ms gate) ou artefatos vermelhos/verdes:
    remove_keys = {
        "LARP_SKIP_EMPTY_LISTS",
        "LARP_LATE_MOST",
        "LARP_MESH_PSO_DEDUP",
        "LARP_MESH_ARG_DEDUP",
        "LARP_TEXTURE_AT_CACHE",
        "LARP_COPY_MEMO",
        "LARP_TILES_EARLY",
        "LARP_AMBIENT_AHEAD",
        "LARP_AMBIENT_RAYMISS",
        "LARP_AMBIENT_HOLD",
        "LARP_AMBIENT_SPECULAR",
    }
    overrides = {
        "LARP_CAPTION_NAME": "Gamer Bunker BR v5.4 — Grand Theft Auto VI",
        "LARP_TRAFFIC_DENSITY": p["traffic"],
        "LARP_CROWD_DENSITY": p["crowd"],
        "LARP_MIP_BIAS": "auto",
        "LARP_FSR_RCAS": p["rcas"],
        "LARP_AMBIENT": "0.68",
        "LARP_AMBIENT_ONCE": "1",
        "LARP_AMBIENT_MOST": "0.85",
        "LARP_AMBIENT_ROOM": "0.55",
        "LARP_AMBIENT_ALONE": "0.90",
        "LARP_AMBIENT_ROUGH": "1",
        "LARP_AMBIENT_WINDOW": "100",
        "LARP_AMBIENT_REFLECT": "1.0",
        "LARP_AMBIENT_ALPHA": "0.75",
        "LARP_AMBIENT_AIR": "1.0",
        "LARP_AMBIENT_CHROMA_SCRUB": "1",
        "LARP_OPAQUE_STATS": "1",
        "LARP_GCN_FLOAT": "1",
        "LARP_RT_SKIP_DEAD": "6",
        "LARP_FOG_NEUTRAL": "5",
        "LARP_PHASE_RATE": "24:0;25:0;26:0;44:0" if cascades == "1" else "24:2;25:0;26:0;44:0",
        "LARP_ASYNC_COMPUTE": "0",
        "LARP_ASYNC_PASS": "0",
        "LARP_FOG_EARLY": "0",
        "LARP_WAIT_SPIN_US": "0",
        "LARP_KEPT_MIPS_MB": "256",
        "LARP_DSTORAGE_STAGING_MB": "128",
        "LARP_DSTORAGE_WORKERS": "6",
        "LARP_LOD_SCALE": "0.26" if state["profile"] == "bruto" else "0.30",
        "LARP_COPYBACK_RATE": "1",
        "LARP_LOG": "warn",
        "LARP_SUBRENDER_WORKERS": "7",
        "LARP_PRELOAD_THREADS": "8",
        "LARP_PIPELINE_COLD_THREADS": "4",
        "LARP_FRAME_CAP": "60",
        "LARP_EVEN_PACING": "1",
        "LARP_PERF_OVERLAY": "mini" if overlay_on else "off",
        "LARP_PANEL_CORNER": "top-left",
        "LARP_PANEL_SCALE": panel_scale,
        "LARP_PANEL_OPACITY": "50",
        "LARP_PANEL_COLOR": "gamerbunker",
        "GBBR_VERSION": "v5.2",
        "LARP_PANEL_SMALL_DETAIL": "on",
    }
    seen = set()
    new_lines = []
    for line in env_lines:
        s = line.strip()
        if s and not s.startswith("#") and "=" in s:
            k = s.split("=", 1)[0].strip()
            if k in remove_keys:
                continue
            if k in overrides:
                new_lines.append(f"{k}={overrides[k]}")
                seen.add(k)
                continue
        new_lines.append(line)
    for k, v in overrides.items():
        if k not in seen:
            new_lines.append(f"{k}={v}")
    ENV_PATH.write_text("\n".join(new_lines) + "\n", encoding="utf-8")


def _to_wine_path(p):
    return "Z:" + str(p).replace("/", "\\")


def _ensure_formas_file(cache_dir):
    """Cria/retorna formas_<W>x<H>.txt correspondente a resolucao interna ativa (necessario para LARP_FOG_EARLY=1 sem aliasing)."""
    res, upscaler, mode = "1920x1080", "dittosr", "performance"
    if SETTINGS_PATH.exists():
        for raw in SETTINGS_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = raw.strip()
            if "=" in s and not s.startswith((";", "#")):
                k, v = [x.strip() for x in s.split("=", 1)]
                if k == "resolution":
                    res = v
                elif k == "upscaler":
                    upscaler = v.lower()
                elif k == "upscaler_mode":
                    mode = v.lower()
    try:
        sw, sh = [int(x) for x in res.lower().split("x", 1)]
    except Exception:
        sw, sh = 1920, 1080
    scale_map = {
        "native": 1.0,
        "ultra quality": 0.77,
        "quality": 2.0 / 3.0,
        "balanced": 0.58,
        "performance": 0.5,
        "ultra performance": 1.0 / 3.0,
    }
    scale = 1.0 if upscaler == "off" else scale_map.get(mode, 0.5)
    def _lado(s):
        return max(1, min(s // 16, int(s * scale / 16.0 + 0.5))) * 16
    w, h = _lado(sw), _lado(sh)
    if w * 2 == sw and h * 2 != sh and w + 16 <= sw:
        w += 16
    while w * sh < h * sw and w + 16 <= sw:
        w += 16
    formas = cache_dir / f"formas_{w}x{h}.txt"
    if not formas.is_file():
        formas.write_text(
            f"t{w}x{h}x1m1f16u5\nt{w}x{h}x1m1f3u5\nt{w}x{h}x1m1f41u1\n"
            f"t{w}x{h}x1m1f61u5\nt{w // 4}x{h}x1m1f42u5\nt{w // 2}x{h // 2}x1m1f34u1\n",
            encoding="utf-8",
        )
    return formas


def launch_game(state, close_callback=None, force_reset=False):
    resolve_game_dir(state)
    game_exe = GAME_DIR / "game_scarlett_master.exe"
    if not game_exe.is_file():
        return (
            False,
            f"Pasta do jogo não encontrada ({GAME_DIR}). Clique em 'Pasta' e selecione a pasta Game do GTA VI!",
        )

    needs_apply = (
        force_reset
        or not SETTINGS_PATH.exists()
        or not TOML_PATH.exists()
        or state.get("applied_profile") != state.get("profile")
    )
    if needs_apply:
        apply_profile_files(state)
        state["applied_profile"] = state["profile"]
    else:
        sync_ingame_settings_to_toml()
    save_state(state)
    set_gpu_mode("high")
    try:
        if DRIVER_MARK.exists():
            DRIVER_MARK.unlink()
    except Exception:
        pass

    umu_root = ENGINE_ROOT.parent
    umu_run = umu_root / "umu" / "zipapp" / "umu-run"
    motor_larp = umu_root / "motor" / "larp.exe"
    if not motor_larp.exists():
        motor_larp = CFG_DIR / "engine" / "amd" / "larp.exe"
    game_exe = GAME_DIR / "game_scarlett_master.exe"

    env = os.environ.copy()
    env.pop("AMD_VULKAN_ICD", None)
    env["RADV_TEX_ANISO"] = "4"
    env.setdefault("DISPLAY", ":0.0")
    env["STAGING_SHARED_MEMORY"] = "1"

    if umu_run.exists() and motor_larp.exists() and game_exe.exists():
        logs_dir = CFG_DIR / "logs"
        logs_dir.mkdir(parents=True, exist_ok=True)
        cache_dir = CFG_DIR / "cache"
        cache_dir.mkdir(parents=True, exist_ok=True)
        w_cfg = _to_wine_path(CFG_DIR)
        w_logs = _to_wine_path(logs_dir)
        formas_file = _ensure_formas_file(cache_dir)

        # Base Proton / umu / RADV 26.3.3 ajustado + Gamer Bunker Engine v5.0 (Base 1.20 + Patches Exclusivos + Mod Menu F4!)
        env.update({
            "GAMEID": "umu-default",
            "UMU_FOLDERS_PATH": str(umu_root),
            "UMU_RUNTIME_UPDATE": "0",
            "PROTONPATH": str(umu_root / "proton"),
            "WINEPREFIX": str(umu_root / "prefixo"),
            "PROTON_FSR4_UPGRADE": "0",
            "PROTON_USE_XALIA": "0",
            "MESA_SHADER_CACHE_DIR": str(umu_root / "mesa"),
            "MESA_SHADER_CACHE_MAX_SIZE": "8G",
            "radv_device_coherent_memory": "true",
            "radv_disable_aniso_single_level": "true",
            "radv_disable_trunc_coord": "true",
            "radv_enable_float16_gfx8": "true",
            "radv_enable_transfer_queue": "true",
            "VKD3D_SHADER_CACHE_PATH": _to_wine_path(cache_dir),
            "LARP_GAME_DIR": _to_wine_path(GAME_DIR),
            "LARP_DATA_DIR": _to_wine_path(CFG_DIR / "data"),
            "LARP_CACHE_DIR": _to_wine_path(cache_dir),
            "LARP_FSR_PATH": _to_wine_path(CFG_DIR / "engine" / "amd" / "fsr"),
            "LARP_DITTOSR_PATH": _to_wine_path(CFG_DIR / "engine" / "amd" / "dittosr"),
            "LARP_TELEMETRY_JSONL": _to_wine_path(logs_dir / "telemetry.jsonl"),
            "LARP_TELEMETRY_INTERVAL_MS": "500",
            "LARP_F16_NATIVE": "1",
            "LARP_LEGACY_NATIVE": "1",
            "LARP_GCN_FLOAT": "1",
            "LARP_OPAQUE_STATS": "1",
            "LARP_AMBIENT_ROOM": "1.2",
            "LARP_ASYNC_COMPUTE": "1",
            "LARP_ASYNC_LOOSE": "14",
            "LARP_ASYNC_PASS": "35",
            "LARP_FOG_EARLY": "1",
            "LARP_POOL_OWN": _to_wine_path(formas_file),
            "LARP_SUBRENDER_ASYNC": "1",
            "LARP_SUBRENDER_EARLY": "24",
            "LARP_FG_BACKEND": "streamline",
            "LARP_FG_HUDLESS": "1",
            "LARP_SKIP_INTRO": "1",
            "LARP_SKIP_BINK": "0",
            "LARP_NO_MODS": "0",
            "LARP_TRAINER": "0",
        })
        icd = umu_root / "driver" / "icd.json"
        if icd.exists():
            env["VK_DRIVER_FILES"] = str(icd)
            env["VK_ICD_FILENAMES"] = str(icd)
            env["RADV_NOITE_CTL"] = str(umu_root / "driver" / "ajustes.txt")
            env["RADV_NOITE_ESTANTE"] = "256"
            env["RADV_NOITE_ID"] = "aco1"
            env["RADV_NOITE_ONDAS"] = "52"
            env["RADV_NOITE_REMAT"] = "1"

        # Le rx580_env.txt POR ULTIMO: nossas configs SEMPRE prevalecem!
        if ENV_PATH.exists():
            for raw in ENV_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
                line = raw.strip()
                if line and not line.startswith("#") and "=" in line:
                    k, v = line.split("=", 1)
                    k = k.strip()
                    v = v.strip().replace("{launcher}", w_cfg).replace("{logs}", w_logs)
                    env[k] = v

        # Garante no_descriptor_heap no VKD3D_CONFIG (obrigatorio na Polaris RX 580/590)
        vkcfg = env.get("VKD3D_CONFIG", "no_staggered_submit")
        if "no_descriptor_heap" not in vkcfg:
            vkcfg = f"{vkcfg},no_descriptor_heap" if vkcfg else "no_descriptor_heap"
        env["VKD3D_CONFIG"] = vkcfg

        log_fp = open(LOG_PATH, "w", encoding="utf-8")
        # Inicia a ponte leve Radio Spotify/Musica em segundo plano (instancia unica, 0% CPU!)
        sp_bridge = Path(__file__).resolve().parent / "spotify_bridge.py"
        if sp_bridge.exists():
            subprocess.Popen(
                [sys.executable, str(sp_bridge)],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                start_new_session=True,
            )
        log_fp.write("Gamer Bunker Engine v5.2 (F10 Janela Central + Mod Menu F4 + Radio Spotify/Musica + Auto-Update)\n")
        log_fp.flush()

        subprocess.Popen(
            [
                "python3", "-I", str(umu_run),
                _to_wine_path(motor_larp),
                "run", _to_wine_path(game_exe),
                "--console", "series-s",
                "--stream-budget", "3200",
                "--execute", "--", "-skipToIIS",
            ],
            cwd=str(CFG_DIR),
            env=env,
            stdin=subprocess.DEVNULL,
            stdout=log_fp,
            stderr=subprocess.STDOUT,
            start_new_session=True,
        )
    else:
        env["LARP_GCN_FLOAT"] = "0"
        subprocess.Popen(
            [str(BACKEND_BIN), "--play"],
            cwd=str(ENGINE_ROOT),
            env=env,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        )
    if state.get("close_on_play", True) and close_callback:
        close_callback()
    return (True, "")


# ---------------- GTK3 Native Binding via ctypes ----------------
gtk = ctypes.CDLL("libgtk-3.so.0")
gdk = ctypes.CDLL("libgdk-3.so.0")
gobj = ctypes.CDLL("libgobject-2.0.so.0")
glib = ctypes.CDLL("libglib-2.0.so.0")

vp = ctypes.c_void_p
cp = ctypes.c_char_p
ci = ctypes.c_int
cu = ctypes.c_uint
cb = ctypes.c_int

gtk.gtk_init.argtypes = [vp, vp]
gtk.gtk_main.argtypes = []
gtk.gtk_main_quit.argtypes = []
gtk.gtk_window_new.argtypes = [ci]
gtk.gtk_window_new.restype = vp
gtk.gtk_window_set_title.argtypes = [vp, cp]
gtk.gtk_window_set_default_size.argtypes = [vp, ci, ci]
gtk.gtk_window_set_position.argtypes = [vp, ci]
gtk.gtk_window_set_resizable.argtypes = [vp, cb]
gtk.gtk_window_set_icon_from_file.argtypes = [vp, cp, vp]
gtk.gtk_window_set_icon_from_file.restype = cb
gtk.gtk_widget_show_all.argtypes = [vp]
gtk.gtk_widget_set_hexpand.argtypes = [vp, cb]
gtk.gtk_widget_set_valign.argtypes = [vp, ci]
gtk.gtk_widget_get_style_context.argtypes = [vp]
gtk.gtk_widget_get_style_context.restype = vp
gtk.gtk_style_context_add_class.argtypes = [vp, cp]
gtk.gtk_style_context_remove_class.argtypes = [vp, cp]

gtk.gtk_box_new.argtypes = [ci, ci]
gtk.gtk_box_new.restype = vp
gtk.gtk_box_pack_start.argtypes = [vp, vp, cb, cb, cu]
gtk.gtk_box_pack_end.argtypes = [vp, vp, cb, cb, cu]
gtk.gtk_container_add.argtypes = [vp, vp]
gtk.gtk_container_set_border_width.argtypes = [vp, cu]

gtk.gtk_label_new.argtypes = [cp]
gtk.gtk_label_new.restype = vp
gtk.gtk_label_set_text.argtypes = [vp, cp]
gtk.gtk_label_set_xalign.argtypes = [vp, ctypes.c_float]
gtk.gtk_label_set_line_wrap.argtypes = [vp, cb]

gtk.gtk_image_new_from_file.argtypes = [cp]
gtk.gtk_image_new_from_file.restype = vp

gtk.gtk_button_new_with_label.argtypes = [cp]
gtk.gtk_button_new_with_label.restype = vp
gtk.gtk_button_set_label.argtypes = [vp, cp]

gtk.gtk_check_button_new_with_label.argtypes = [cp]
gtk.gtk_check_button_new_with_label.restype = vp
gtk.gtk_toggle_button_set_active.argtypes = [vp, cb]
gtk.gtk_toggle_button_get_active.argtypes = [vp]
gtk.gtk_toggle_button_get_active.restype = cb

gtk.gtk_css_provider_new.restype = vp
gtk.gtk_css_provider_load_from_data.argtypes = [vp, cp, ctypes.c_ssize_t, vp]
gtk.gtk_css_provider_load_from_data.restype = cb
gdk.gdk_screen_get_default.restype = vp
gtk.gtk_style_context_add_provider_for_screen.argtypes = [vp, vp, cu]

CALLBACK0 = ctypes.CFUNCTYPE(None, vp, vp)
gobj.g_signal_connect_data.argtypes = [vp, cp, vp, vp, vp, ci]
gobj.g_signal_connect_data.restype = ctypes.c_ulong

IDLE_CB = ctypes.CFUNCTYPE(cb, vp)
glib.g_idle_add.argtypes = [IDLE_CB, vp]
glib.g_idle_add.restype = cu


def _b(s):
    return s.encode("utf-8")


def add_class(w, cls):
    ctx = gtk.gtk_widget_get_style_context(w)
    gtk.gtk_style_context_add_class(ctx, _b(cls))


def rem_class(w, cls):
    ctx = gtk.gtk_widget_get_style_context(w)
    gtk.gtk_style_context_remove_class(ctx, _b(cls))


class GamerBunkerApp:
    def __init__(self):
        self.state = load_state()
        self._refs = []
        self.profile_btns = {}
        self.fg_btns = {}
        self.bar_btns = {}
        self._build_ui()

    def connect(self, widget, signal, fn):
        cb_fn = CALLBACK0(lambda w, d: fn())
        self._refs.append(cb_fn)
        gobj.g_signal_connect_data(widget, _b(signal), ctypes.cast(cb_fn, vp), None, None, 0)

    def _apply_css(self):
        if SPLASH_IMG.exists():
            bg_rule = (
                'background-image: linear-gradient(135deg, rgba(8,10,18,0.88) 0%, '
                'rgba(14,12,28,0.80) 55%, rgba(6,16,26,0.92) 100%), '
                f'url("file://{SPLASH_IMG}"); background-size: cover; background-position: center;'
            )
        else:
            bg_rule = "background: linear-gradient(135deg, #090d18, #140f24, #081826);"

        css = f"""
        window {{
            {bg_rule}
            color: #eef2ff;
            font-family: "Noto Sans", "DejaVu Sans", sans-serif;
        }}
        .glass-card {{
            background-color: rgba(11, 15, 26, 0.82);
            border: 1px solid rgba(255, 255, 255, 0.11);
            border-radius: 12px;
            padding: 10px 14px;
        }}
        .brand-title {{
            font-size: 24px;
            font-weight: 900;
            letter-spacing: 2px;
            color: #ffffff;
        }}
        .brand-sub {{
            font-size: 11.5px;
            font-weight: 700;
            color: #00e5ff;
            letter-spacing: 1px;
        }}
        .tag-pill {{
            background: linear-gradient(90deg, rgba(255,46,136,0.28), rgba(0,229,255,0.22));
            border: 1px solid rgba(255, 46, 136, 0.55);
            border-radius: 999px;
            padding: 4px 12px;
            font-size: 11px;
            font-weight: 800;
            color: #ffd6ea;
        }}
        .section-lbl {{
            font-size: 11px;
            font-weight: 800;
            color: #8fa3c7;
            letter-spacing: 1.2px;
        }}
        .hw-lbl {{
            font-size: 11.5px;
            color: #b7c8e6;
        }}
        .status-lbl {{
            font-size: 12px;
            font-weight: 600;
            color: #7ef7c7;
        }}
        .desc-lbl {{
            font-size: 11.5px;
            color: #cfd9ec;
        }}
        button.prof-btn {{
            background-image: none;
            background-color: rgba(20, 26, 44, 0.78);
            border: 1px solid rgba(255, 255, 255, 0.14);
            border-radius: 10px;
            color: #d6e2f7;
            font-weight: 700;
            font-size: 12px;
            padding: 9px 10px;
        }}
        button.prof-btn:hover {{
            background-color: rgba(34, 45, 76, 0.90);
            border-color: rgba(0, 229, 255, 0.55);
        }}
        button.prof-active {{
            background-image: linear-gradient(90deg, rgba(255, 46, 136, 0.32), rgba(0, 229, 255, 0.24));
            border: 1.5px solid #00e5ff;
            color: #ffffff;
        }}
        button.chip-btn {{
            background-image: none;
            background-color: rgba(18, 24, 40, 0.80);
            border: 1px solid rgba(255, 255, 255, 0.14);
            border-radius: 8px;
            color: #c5d4ee;
            font-weight: 700;
            font-size: 11px;
            padding: 5px 11px;
        }}
        button.chip-active {{
            background-image: none;
            background-color: rgba(0, 229, 255, 0.22);
            border-color: #00e5ff;
            color: #ffffff;
        }}
        button.play-btn {{
            background-image: linear-gradient(90deg, #ff2e88 0%, #ff6b2b 52%, #00c6ff 100%);
            border: none;
            border-radius: 12px;
            color: #ffffff;
            font-size: 15px;
            font-weight: 900;
            letter-spacing: 1.4px;
            padding: 12px 20px;
        }}
        button.play-btn:hover {{
            background-image: linear-gradient(90deg, #ff4796 0%, #ff8247 52%, #29d4ff 100%);
        }}
        button.util-btn {{
            background-image: none;
            background-color: rgba(15, 21, 35, 0.85);
            border: 1px solid rgba(255, 255, 255, 0.12);
            border-radius: 8px;
            color: #b7c8e6;
            font-size: 11px;
            font-weight: 700;
            padding: 6px 10px;
        }}
        button.util-btn:hover {{
            background-color: rgba(28, 38, 62, 0.92);
            color: #ffffff;
        }}
        .yt-card {{
            background-color: rgba(16, 12, 24, 0.88);
            border: 1.5px solid rgba(255, 46, 85, 0.65);
            border-radius: 12px;
            padding: 7px 10px;
        }}
        .yt-handle {{
            font-size: 13px;
            font-weight: 900;
            color: #ffffff;
            letter-spacing: 0.6px;
        }}
        .yt-sub {{
            font-size: 10.5px;
            font-weight: 700;
            color: #ff6b81;
        }}
        button.yt-btn {{
            background-image: linear-gradient(90deg, #e52d27 0%, #ff2e63 100%);
            border: none;
            border-radius: 8px;
            color: #ffffff;
            font-size: 11px;
            font-weight: 900;
            padding: 5px 10px;
        }}
        button.yt-btn:hover {{
            background-image: linear-gradient(90deg, #ff3b30 0%, #ff4d7d 100%);
        }}
        checkbutton {{
            color: #c7d6f0;
            font-size: 11.5px;
        }}
        """
        prov = gtk.gtk_css_provider_new()
        gtk.gtk_css_provider_load_from_data(prov, _b(css), -1, None)
        gtk.gtk_style_context_add_provider_for_screen(gdk.gdk_screen_get_default(), prov, 800)

    def _build_ui(self):
        self._apply_css()
        self.win = gtk.gtk_window_new(0)
        gtk.gtk_window_set_title(self.win, _b(f"Gamer Bunker BR {APP_VERSION} — Grand Theft Auto VI"))
        gtk.gtk_window_set_default_size(self.win, 860, 495)
        gtk.gtk_window_set_position(self.win, 1)
        gtk.gtk_window_set_resizable(self.win, 0)
        if ICON_PATH.exists():
            gtk.gtk_window_set_icon_from_file(self.win, _b(str(ICON_PATH)), None)
        self.connect(self.win, "destroy", gtk.gtk_main_quit)

        root = gtk.gtk_box_new(1, 9)
        gtk.gtk_container_set_border_width(root, 14)
        gtk.gtk_container_add(self.win, root)

        header = gtk.gtk_box_new(0, 12)
        h_left = gtk.gtk_box_new(1, 3)
        lbl_title = gtk.gtk_label_new(_b(f"GAMER BUNKER BR {APP_VERSION}"))
        add_class(lbl_title, "brand-title")
        gtk.gtk_label_set_xalign(lbl_title, 0.0)
        lbl_sub = gtk.gtk_label_new(_b("MOTOR v5.0 (ANTI-FREEZE + CHUVA + CORES 0ms)  •  MOD MENU F4  •  AUTO-UPDATE"))
        add_class(lbl_sub, "brand-sub")
        gtk.gtk_label_set_xalign(lbl_sub, 0.0)
        pill = gtk.gtk_label_new(_b("LITE  •  0% CPU IN-GAME  •  2.714 SKINS SEM LOOP + LIMPAR POLICIA"))
        add_class(pill, "tag-pill")
        gtk.gtk_label_set_xalign(pill, 0.0)
        gtk.gtk_box_pack_start(h_left, lbl_title, 0, 0, 0)
        gtk.gtk_box_pack_start(h_left, lbl_sub, 0, 0, 0)
        gtk.gtk_box_pack_start(h_left, pill, 0, 0, 4)
        gtk.gtk_box_pack_start(header, h_left, 1, 1, 0)

        # --- YouTube QR Code & Channel Card (top-right corner) ---
        yt_card = gtk.gtk_box_new(0, 10)
        add_class(yt_card, "yt-card")
        yt_info = gtk.gtk_box_new(1, 4)
        gtk.gtk_widget_set_valign(yt_info, 3)
        lbl_yt_sub = gtk.gtk_label_new(_b("CANAL OFICIAL NO YOUTUBE"))
        add_class(lbl_yt_sub, "yt-sub")
        gtk.gtk_label_set_xalign(lbl_yt_sub, 0.0)
        lbl_yt_handle = gtk.gtk_label_new(_b("@GAMER-BUNKER-BR"))
        add_class(lbl_yt_handle, "yt-handle")
        gtk.gtk_label_set_xalign(lbl_yt_handle, 0.0)
        btn_yt = gtk.gtk_button_new_with_label(_b("▶  ABRIR CANAL YOUTUBE"))
        self.youtube_btn = btn_yt
        add_class(btn_yt, "yt-btn")
        self.connect(btn_yt, "clicked", lambda: subprocess.Popen(["xdg-open", YOUTUBE_URL]))
        gtk.gtk_box_pack_start(yt_info, lbl_yt_sub, 0, 0, 0)
        gtk.gtk_box_pack_start(yt_info, lbl_yt_handle, 0, 0, 0)
        gtk.gtk_box_pack_start(yt_info, btn_yt, 0, 0, 2)
        gtk.gtk_box_pack_start(yt_card, yt_info, 0, 0, 0)
        if QR_PATH.exists():
            qr_img = gtk.gtk_image_new_from_file(_b(str(QR_PATH)))
            gtk.gtk_box_pack_end(yt_card, qr_img, 0, 0, 0)
        gtk.gtk_box_pack_end(header, yt_card, 0, 0, 0)
        gtk.gtk_box_pack_start(root, header, 0, 0, 0)

        hw_card = gtk.gtk_box_new(1, 3)
        add_class(hw_card, "glass-card")
        lbl_hw = gtk.gtk_label_new(_b(read_hw_info()))
        add_class(lbl_hw, "hw-lbl")
        gtk.gtk_label_set_xalign(lbl_hw, 0.0)
        self.lbl_status = gtk.gtk_label_new(_b(read_last_fps()))
        add_class(self.lbl_status, "status-lbl")
        gtk.gtk_label_set_xalign(self.lbl_status, 0.0)
        gtk.gtk_box_pack_start(hw_card, lbl_hw, 0, 0, 0)
        gtk.gtk_box_pack_start(hw_card, self.lbl_status, 0, 0, 0)
        gtk.gtk_box_pack_start(root, hw_card, 0, 0, 0)

        prof_card = gtk.gtk_box_new(1, 8)
        add_class(prof_card, "glass-card")
        sec1 = gtk.gtk_label_new(_b("PERFIL GAMER BUNKER BR (ZONA NÍTIDA + CORTE DE HORIZONTE + 384MB MIPS)"))
        add_class(sec1, "section-lbl")
        gtk.gtk_label_set_xalign(sec1, 0.0)
        gtk.gtk_box_pack_start(prof_card, sec1, 0, 0, 0)

        p_row = gtk.gtk_box_new(0, 8)
        for key in ("fluido", "bruto", "realismo"):
            pr = PROFILES[key]
            btn = gtk.gtk_button_new_with_label(_b(f"{pr['name']}\n[{pr['badge']}]"))
            add_class(btn, "prof-btn")
            gtk.gtk_widget_set_hexpand(btn, 1)
            self.profile_btns[key] = btn
            self.connect(btn, "clicked", lambda k=key: self._select_profile(k))
            gtk.gtk_box_pack_start(p_row, btn, 1, 1, 0)
        gtk.gtk_box_pack_start(prof_card, p_row, 0, 0, 0)

        self.lbl_prof_desc = gtk.gtk_label_new(_b(""))
        add_class(self.lbl_prof_desc, "desc-lbl")
        gtk.gtk_label_set_xalign(self.lbl_prof_desc, 0.0)
        gtk.gtk_label_set_line_wrap(self.lbl_prof_desc, 1)
        gtk.gtk_box_pack_start(prof_card, self.lbl_prof_desc, 0, 0, 0)
        gtk.gtk_box_pack_start(root, prof_card, 0, 0, 0)

        tune_card = gtk.gtk_box_new(1, 8)
        add_class(tune_card, "glass-card")

        row_fg = gtk.gtk_box_new(0, 8)
        l_fg = gtk.gtk_label_new(_b("FRAME GENERATION (FSR 3.1.6):"))
        add_class(l_fg, "section-lbl")
        gtk.gtk_box_pack_start(row_fg, l_fg, 0, 0, 0)
        for key, label in [("auto", "Do Perfil"), ("2x", "FSR 2x (Mais FPS)"), ("off", "Desligada (Bruto)")]:
            b = gtk.gtk_button_new_with_label(_b(label))
            add_class(b, "chip-btn")
            self.fg_btns[key] = b
            self.connect(b, "clicked", lambda k=key: self._select_fg(k))
            gtk.gtk_box_pack_start(row_fg, b, 0, 0, 0)
        gtk.gtk_box_pack_start(tune_card, row_fg, 0, 0, 0)

        row_bar = gtk.gtk_box_new(0, 8)
        l_bar = gtk.gtk_label_new(_b("BARRA HORIZONTAL DE FPS:"))
        add_class(l_bar, "section-lbl")
        gtk.gtk_box_pack_start(row_bar, l_bar, 0, 0, 0)
        for key, label in [("140", "Grande (140%)"), ("100", "Compacta (100%)"), ("off", "Oculta")]:
            b = gtk.gtk_button_new_with_label(_b(label))
            add_class(b, "chip-btn")
            self.bar_btns[key] = b
            self.connect(b, "clicked", lambda k=key: self._select_bar(k))
            gtk.gtk_box_pack_start(row_bar, b, 0, 0, 0)
        gtk.gtk_box_pack_start(tune_card, row_bar, 0, 0, 0)

        self.chk_close = gtk.gtk_check_button_new_with_label(
            _b("Fechar Gamer Bunker BR ao jogar (0% CPU/RAM) + Auto-Boost Seguro 1340 MHz / 145W")
        )
        gtk.gtk_toggle_button_set_active(self.chk_close, 1 if self.state.get("close_on_play", True) else 0)
        self.connect(self.chk_close, "toggled", self._on_close_toggle)
        gtk.gtk_box_pack_start(tune_card, self.chk_close, 0, 0, 0)
        gtk.gtk_box_pack_start(root, tune_card, 0, 0, 0)

        footer = gtk.gtk_box_new(0, 8)
        ub_pick = gtk.gtk_button_new_with_label(_b("📂 Pasta"))
        self.pick_game_btn = ub_pick
        add_class(ub_pick, "util-btn")
        self.connect(ub_pick, "clicked", self._on_pick_game_dir)
        gtk.gtk_box_pack_start(footer, ub_pick, 0, 0, 0)

        ub_game = gtk.gtk_button_new_with_label(_b("Jogo"))
        self.game_dir_btn = ub_game
        add_class(ub_game, "util-btn")
        self.connect(ub_game, "clicked", lambda: subprocess.Popen(["xdg-open", str(resolve_game_dir(self.state))]))
        gtk.gtk_box_pack_start(footer, ub_game, 0, 0, 0)

        for label, target in [
            ("Saves", str(SAVES_PATH)),
            ("Log FPS", str(LOG_PATH)),
        ]:
            ub = gtk.gtk_button_new_with_label(_b(label))
            if label == "Saves":
                self.saves_btn = ub
            else:
                self.log_btn = ub
            add_class(ub, "util-btn")
            self.connect(ub, "clicked", lambda t=target: subprocess.Popen(["xdg-open", t]))
            gtk.gtk_box_pack_start(footer, ub, 0, 0, 0)

        ub_reset = gtk.gtk_button_new_with_label(_b("↺ Padrão"))
        self.reset_profile_btn = ub_reset
        add_class(ub_reset, "util-btn")
        self.connect(ub_reset, "clicked", self._on_reset_profile)
        gtk.gtk_box_pack_start(footer, ub_reset, 0, 0, 0)

        self.ub_update = gtk.gtk_button_new_with_label(_b("⬇ Atualizar"))
        add_class(self.ub_update, "util-btn")
        self.connect(self.ub_update, "clicked", self._on_check_update)
        gtk.gtk_box_pack_start(footer, self.ub_update, 0, 0, 0)

        ub_eco = gtk.gtk_button_new_with_label(_b("GPU Auto"))
        self.gpu_auto_btn = ub_eco
        add_class(ub_eco, "util-btn")
        self.connect(ub_eco, "clicked", self._on_gpu_auto)
        gtk.gtk_box_pack_start(footer, ub_eco, 0, 0, 0)

        ub_about = gtk.gtk_button_new_with_label(_b("Sobre"))
        self.about_btn = ub_about
        add_class(ub_about, "util-btn")
        self.connect(ub_about, "clicked", self._on_about)
        gtk.gtk_box_pack_start(footer, ub_about, 0, 0, 0)

        self.btn_play = gtk.gtk_button_new_with_label(_b("▶  JOGAR GTA VI  —  GAMER BUNKER BR"))
        add_class(self.btn_play, "play-btn")
        gtk.gtk_widget_set_hexpand(self.btn_play, 1)
        self.connect(self.btn_play, "clicked", self._on_play)
        gtk.gtk_box_pack_end(footer, self.btn_play, 1, 1, 0)
        gtk.gtk_box_pack_end(root, footer, 0, 0, 0)

        self._refresh_ui()
        gtk.gtk_widget_show_all(self.win)

    def _refresh_ui(self):
        cur_p = self.state["profile"]
        for k, b in self.profile_btns.items():
            if k == cur_p:
                add_class(b, "prof-active")
            else:
                rem_class(b, "prof-active")
        gtk.gtk_label_set_text(self.lbl_prof_desc, _b(PROFILES[cur_p]["desc"]))

        for k, b in self.fg_btns.items():
            if k == self.state.get("fg_override", "auto"):
                add_class(b, "chip-active")
            else:
                rem_class(b, "chip-active")

        for k, b in self.bar_btns.items():
            if k == self.state.get("fps_bar", "140"):
                add_class(b, "chip-active")
            else:
                rem_class(b, "chip-active")

    def _select_profile(self, key):
        changed = key != self.state.get("applied_profile")
        self.state["profile"] = key
        if changed:
            apply_profile_files(self.state)
            self.state["applied_profile"] = key
            save_state(self.state)
            gtk.gtk_label_set_text(
                self.lbl_status,
                _b(f"Perfil alterado: {PROFILES[key]['name']} • Padrão aplicado!"),
            )
        else:
            save_state(self.state)
            gtk.gtk_label_set_text(
                self.lbl_status,
                _b("Perfil já ativo — alterações salvas no jogo preservadas (use '↺ Restaurar Padrão' para resetar)."),
            )
        self._refresh_ui()

    def _on_reset_profile(self):
        key = self.state["profile"]
        apply_profile_files(self.state)
        self.state["applied_profile"] = key
        save_state(self.state)
        self._refresh_ui()
        gtk.gtk_label_set_text(
            self.lbl_status,
            _b(f"↺ Padrão restaurado para: {PROFILES[key]['name']}!"),
        )

    def _select_fg(self, key):
        self.state["fg_override"] = key
        save_state(self.state)
        update_quick_options(fg_override=key, profile=self.state["profile"])
        self._refresh_ui()

    def _select_bar(self, key):
        self.state["fps_bar"] = key
        save_state(self.state)
        update_quick_options(fps_bar=key, profile=self.state["profile"])
        self._refresh_ui()

    def _on_close_toggle(self):
        self.state["close_on_play"] = bool(gtk.gtk_toggle_button_get_active(self.chk_close))
        save_state(self.state)

    def _on_pick_game_dir(self):
        global GAME_DIR, SPLASH_IMG
        start_dir = str(GAME_DIR) if GAME_DIR.exists() else str(Path.home())
        picked = ""
        try:
            if shutil.which("zenity"):
                res = subprocess.run(
                    [
                        "zenity", "--file-selection", "--directory",
                        "--title=Selecione a pasta 'Game' do GTA VI",
                        f"--filename={start_dir}/",
                    ],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.DEVNULL,
                    text=True,
                )
                if res.returncode == 0:
                    picked = res.stdout.strip()
            elif shutil.which("kdialog"):
                res = subprocess.run(
                    ["kdialog", "--getexistingdirectory", start_dir, "--title", "Selecione a pasta 'Game' do GTA VI"],
                    stdout=subprocess.PIPE,
                    stderr=subprocess.DEVNULL,
                    text=True,
                )
                if res.returncode == 0:
                    picked = res.stdout.strip()
            else:
                gtk.gtk_label_set_text(
                    self.lbl_status,
                    _b("Instale zenity/kdialog ou rode ./instalar-linux.sh para configurar a pasta do jogo."),
                )
                return
        except Exception as exc:
            gtk.gtk_label_set_text(self.lbl_status, _b(f"Erro ao abrir seletor de pasta: {exc}"))
            return

        if not picked:
            return
        norm = _normalize_game_dir(picked)
        if norm is None:
            gtk.gtk_label_set_text(
                self.lbl_status,
                _b(f"❌ game_scarlett_master.exe não encontrado em: {picked}"),
            )
            return
        GAME_DIR = norm
        SPLASH_IMG = GAME_DIR / "xbs_splash.png"
        self.state["game_dir"] = str(GAME_DIR)
        save_state(self.state)
        _write_toml_game_dir(GAME_DIR)
        gtk.gtk_label_set_text(self.lbl_status, _b(f"✅ Pasta do jogo salva: {GAME_DIR}"))

    def _on_gpu_auto(self):
        if set_gpu_mode("auto"):
            gtk.gtk_label_set_text(self.lbl_status, _b("GPU devolvida para modo Auto (economia em repouso)."))

    def _set_status_async(self, text):
        cb = IDLE_CB(lambda _: (gtk.gtk_label_set_text(self.lbl_status, _b(text)), 0)[1])
        self._refs.append(cb)
        glib.g_idle_add(cb, None)

    def _on_check_update(self):
        self._set_status_async(f"Verificando atualizações no GitHub (atual: {APP_VERSION})...")

        def worker():
            try:
                def ver_tuple(v):
                    nums = [int(x) for x in re.findall(r"\d+", str(v))]
                    return tuple(nums) if nums else (0,)

                req = urllib.request.Request(
                    GITHUB_RELEASE_API,
                    headers={"User-Agent": "GamerBunkerBR-Updater", "Accept": "application/vnd.github+json"},
                )
                with urllib.request.urlopen(req, timeout=15) as resp:
                    rel = json.loads(resp.read().decode("utf-8"))
                remote_tag = str(rel.get("tag_name") or "").strip()
                if not remote_tag:
                    self._set_status_async("Não foi possível ler a versão no GitHub.")
                    return
                if ver_tuple(remote_tag) <= ver_tuple(APP_VERSION):
                    self._set_status_async(f"✅ Você já está na versão mais recente ({APP_VERSION})!")
                    return

                asset_url = None
                asset_name = ""
                for a in rel.get("assets", []):
                    nm = str(a.get("name") or "")
                    if "Linux" in nm and nm.endswith(".tar.xz"):
                        asset_url = a.get("browser_download_url")
                        asset_name = nm
                        break
                if not asset_url:
                    self._set_status_async(f"Nova versão {remote_tag} encontrada, mas pacote Linux não está disponível ainda.")
                    return

                self._set_status_async(f"⬇ Baixando atualização {remote_tag} ({asset_name})...")
                tmp_dir = Path(tempfile.mkdtemp(prefix="gbbr_upd_"))
                try:
                    arc = tmp_dir / asset_name
                    req_dl = urllib.request.Request(asset_url, headers={"User-Agent": "GamerBunkerBR-Updater"})
                    with urllib.request.urlopen(req_dl, timeout=180) as r_dl, arc.open("wb") as out_f:
                        shutil.copyfileobj(r_dl, out_f, 1024 * 256)

                    self._set_status_async(f"📦 Aplicando {remote_tag} (preservando seus saves e configurações)...")
                    ext_dir = tmp_dir / "ext"
                    ext_dir.mkdir(parents=True, exist_ok=True)
                    with tarfile.open(arc, "r:xz") as tf:
                        tf.extractall(ext_dir, filter="data")

                    roots = [p for p in ext_dir.iterdir() if p.is_dir()]
                    if not roots:
                        raise RuntimeError("Pacote de atualização vazio.")
                    pkg = roots[0]

                    # 1) Atualiza motor larp.exe de forma atomica (nunca corrompe!)
                    new_larp = pkg / "engine_pack" / "AconteseAMDLegacy" / "engine" / "amd" / "larp.exe"
                    dst_larp = CFG_DIR / "engine" / "amd" / "larp.exe"
                    if new_larp.exists():
                        dst_larp.parent.mkdir(parents=True, exist_ok=True)
                        tmp_exe = dst_larp.with_suffix(".exe.new")
                        shutil.copy2(new_larp, tmp_exe)
                        os.replace(tmp_exe, dst_larp)

                    # 2) Atualiza pasta mods (preservando logs/saves) + garante symlink motor/mods
                    new_mods = pkg / "engine_pack" / "AconteseAMDLegacy" / "engine" / "amd" / "mods"
                    dst_mods = CFG_DIR / "engine" / "amd" / "mods"
                    if new_mods.exists():
                        for src_f in new_mods.rglob("*"):
                            if src_f.is_file():
                                rel_p = src_f.relative_to(new_mods)
                                target_f = dst_mods / rel_p
                                target_f.parent.mkdir(parents=True, exist_ok=True)
                                tmp_f = target_f.with_name(target_f.name + ".new")
                                shutil.copy2(src_f, tmp_f)
                                os.replace(tmp_f, target_f)
                        motor_mods = Path.home() / ".local" / "share" / "AconteseAMDLegacy" / "motor" / "mods"
                        motor_mods.parent.mkdir(parents=True, exist_ok=True)
                        if motor_mods.is_symlink() or not motor_mods.exists():
                            try:
                                if motor_mods.is_symlink():
                                    motor_mods.unlink()
                                motor_mods.symlink_to(dst_mods)
                            except Exception:
                                pass

                    # 3) Atualiza visual_1c.txt e PROVENANCE.md (SEM tocar em settings.ini nem saves!)
                    for fn in ("visual_1c.txt", "PROVENANCE.md"):
                        sf = pkg / "engine_pack" / "AconteseAMDLegacy" / fn
                        if sf.exists():
                            shutil.copy2(sf, CFG_DIR / fn)

                    # 4) Atualiza scripts do launcher preservando GAME_DIR e HOME do usuario
                    resolve_game_dir(self.state)
                    launcher_dir = Path(__file__).resolve().parent
                    new_launcher = pkg / "launcher" / "bunker_br_launcher.py"
                    if new_launcher.exists():
                        txt = new_launcher.read_text(encoding="utf-8")
                        txt = txt.replace("__GAME_DIR__", str(GAME_DIR))
                        txt = re.sub(
                            r'^GAME_DIR\s*=\s*Path\([^\n]*\)$',
                            f"GAME_DIR = Path({repr(str(GAME_DIR))})",
                            txt,
                            flags=re.M,
                        )
                        txt = txt.replace("/home/sambox", str(Path.home()))
                        tmp_py = launcher_dir / "bunker_br_launcher.py.new"
                        tmp_py.write_text(txt, encoding="utf-8")
                        os.chmod(tmp_py, 0o755)
                        os.replace(tmp_py, launcher_dir / "bunker_br_launcher.py")
                    for extra_py in ("companion_phone.py", "show_phone_qr.py", "spotify_bridge.py"):
                        sf = pkg / "launcher" / extra_py
                        if sf.exists():
                            txt = sf.read_text(encoding="utf-8").replace("/home/sambox", str(Path.home()))
                            dst_e = launcher_dir / extra_py
                            dst_e.write_text(txt, encoding="utf-8")
                            os.chmod(dst_e, 0o755)

                    self._set_status_async(f"🎉 Atualizado para {remote_tag} com sucesso! Feche e abra o Gamer Bunker BR.")
                finally:
                    shutil.rmtree(tmp_dir, ignore_errors=True)
            except Exception as exc:
                self._set_status_async(f"Erro ao verificar atualização: {exc}")

        threading.Thread(target=worker, daemon=True).start()

    def _on_about(self):
        prov = CFG_DIR / "PROVENANCE.md"
        if prov.exists():
            subprocess.Popen(["xdg-open", str(prov)])
        gtk.gtk_label_set_text(
            self.lbl_status,
            _b(f"Gamer Bunker BR {APP_VERSION} (GPL-3.0) • Motor Gamer Bunker BR + ViceHook (MIT)"),
        )

    def _on_play(self):
        gtk.gtk_button_set_label(self.btn_play, _b("ATIVANDO BOOST GPU & INICIANDO GTA VI..."))
        gtk.gtk_label_set_text(self.lbl_status, _b("Gamer Bunker BR: Boost 1330 MHz ativo • Iniciando motor..."))

        def worker():
            ok, msg = launch_game(self.state)
            if not ok:
                def _show_err(_):
                    gtk.gtk_button_set_label(self.btn_play, _b("▶  JOGAR GTA VI  —  GAMER BUNKER BR"))
                    gtk.gtk_label_set_text(self.lbl_status, _b(msg))
                    return 0
                cb = IDLE_CB(_show_err)
                self._refs.append(cb)
                glib.g_idle_add(cb, None)
                return
            if self.state.get("close_on_play", True):
                time.sleep(1.0)
                cb = IDLE_CB(lambda _: (gtk.gtk_main_quit(), 0)[1])
                self._refs.append(cb)
                glib.g_idle_add(cb, None)

        threading.Thread(target=worker, daemon=True).start()


def run_ui_self_test(picked_game):
    """Exercise the production GTK widgets while isolating external side effects."""
    from types import SimpleNamespace
    from unittest.mock import patch

    def check(ok, message):
        if not ok:
            raise AssertionError(message)
        print(f"PASS: {message}", flush=True)

    gtk.gtk_init(None, None)
    gtk.gtk_button_clicked.argtypes = [vp]
    gtk.gtk_button_clicked.restype = None
    gtk.gtk_label_get_text.argtypes = [vp]
    gtk.gtk_label_get_text.restype = cp
    glib.g_main_context_iteration.argtypes = [vp, ci]
    glib.g_main_context_iteration.restype = ci
    app = GamerBunkerApp()

    for key, resolution in (
        ("fluido", "1920x1080"),
        ("bruto", "1664x936"),
        ("realismo", "1920x1080"),
    ):
        gtk.gtk_button_clicked(app.profile_btns[key])
        check(app.state["profile"] == key, f"{key} profile button updates state")
        check(
            f"resolution = {resolution}" in SETTINGS_PATH.read_text(encoding="utf-8"),
            f"{key} profile writes its expected resolution",
        )

    for key in ("auto", "2x", "off"):
        gtk.gtk_button_clicked(app.fg_btns[key])
        expected = (
            PROFILES[app.state["profile"]]["frame_generation"] if key == "auto" else key
        )
        check(app.state["fg_override"] == key, f"frame generation {key} updates state")
        check(
            f"frame_generation = {expected}" in SETTINGS_PATH.read_text(encoding="utf-8"),
            f"frame generation {key} writes settings",
        )

    for key in ("140", "100", "off"):
        gtk.gtk_button_clicked(app.bar_btns[key])
        enabled = "false" if key == "off" else "true"
        check(app.state["fps_bar"] == key, f"FPS overlay {key} updates state")
        check(
            f"perf_overlay = {enabled}" in TOML_PATH.read_text(encoding="utf-8"),
            f"FPS overlay {key} writes engine configuration",
        )

    gtk.gtk_toggle_button_set_active(app.chk_close, 0)
    check(app.state["close_on_play"] is False, "close-on-play checkbox persists")
    gtk.gtk_toggle_button_set_active(app.chk_close, 1)
    check(app.state["close_on_play"] is True, "close-on-play checkbox can be re-enabled")

    dialog_result = SimpleNamespace(returncode=0, stdout=f"{picked_game}\n")
    with patch.object(shutil, "which", return_value="/usr/bin/zenity"), patch.object(
        subprocess, "run", return_value=dialog_result
    ):
        gtk.gtk_button_clicked(app.pick_game_btn)
    check(app.state["game_dir"] == picked_game, "folder picker stores selected path")
    check(
        json.loads(STATE_PATH.read_text(encoding="utf-8"))["game_dir"] == picked_game,
        "folder picker selection persists",
    )

    with patch.object(subprocess, "Popen") as popen:
        gtk.gtk_button_clicked(app.youtube_btn)
        gtk.gtk_button_clicked(app.game_dir_btn)
        gtk.gtk_button_clicked(app.saves_btn)
        gtk.gtk_button_clicked(app.log_btn)
        gtk.gtk_button_clicked(app.about_btn)
        check(popen.call_count == 4, "external-link and folder buttons dispatch safely")

    gtk.gtk_button_clicked(app.reset_profile_btn)
    check(
        app.state["applied_profile"] == app.state["profile"],
        "restore-default button reapplies the selected profile",
    )

    with patch.object(sys.modules[__name__], "set_gpu_mode", return_value=True):
        gtk.gtk_button_clicked(app.gpu_auto_btn)
    check(
        b"modo Auto" in gtk.gtk_label_get_text(app.lbl_status),
        "GPU Auto button updates the status",
    )

    statuses = []
    app._set_status_async = statuses.append

    class ImmediateThread:
        def __init__(self, target, **_kwargs):
            self.target = target

        def start(self):
            self.target()

    class FakeResponse:
        def __enter__(self):
            return self

        def __exit__(self, *_args):
            return False

        def read(self):
            return json.dumps({"tag_name": APP_VERSION}).encode()

    with patch.object(threading, "Thread", ImmediateThread), patch.object(
        urllib.request, "urlopen", return_value=FakeResponse()
    ):
        gtk.gtk_button_clicked(app.ub_update)
    check(
        any("versão mais recente" in status for status in statuses),
        "update button handles an up-to-date release",
    )

    with patch.object(
        sys.modules[__name__], "launch_game", return_value=(False, "Teste: jogo interceptado")
    ), patch.object(threading, "Thread", ImmediateThread):
        gtk.gtk_button_clicked(app.btn_play)
    while glib.g_main_context_iteration(None, 0):
        pass
    check(
        b"Teste: jogo interceptado" in gtk.gtk_label_get_text(app.lbl_status),
        "play button reports launch errors without crashing the interface",
    )


def main():
    if "--ui-self-test" in sys.argv:
        try:
            picked_game = sys.argv[sys.argv.index("--ui-self-test") + 1]
        except IndexError:
            raise SystemExit("Uso: gamer-bunker-br --ui-self-test /caminho/para/Game")
        run_ui_self_test(picked_game)
        return
    if "--version" in sys.argv:
        print(f"Gamer Bunker BR {APP_VERSION} (Linux x86_64)")
        return
    if "--play" in sys.argv:
        st = load_state()
        ok, msg = launch_game(st)
        if not ok:
            print(msg, file=sys.stderr)
            sys.exit(1)
        return
    if "--apply" in sys.argv:
        st = load_state(discover_game=False)
        apply_profile_files(st, discover_game=False)
        st["applied_profile"] = st["profile"]
        save_state(st)
        print("Gamer Bunker BR profile applied:", st["profile"])
        return

    gtk.gtk_init(None, None)
    app = GamerBunkerApp()
    gtk.gtk_main()


if __name__ == "__main__":
    main()
