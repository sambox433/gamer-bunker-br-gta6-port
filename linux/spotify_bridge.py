#!/usr/bin/env python3
"""
Gamer Bunker BR — Ponte Radio Spotify / Musica (Linux MPRIS2, 0% perda de FPS)
Controla Spotify Desktop, Spotify Web (Chrome/Brave/Firefox) e YouTube Music
direto pelo Mod Menu F4 do GTA VI ou pelo Celular do Jason Wi-Fi!
"""

import fcntl
import os
import re
import subprocess
import sys
import time
from pathlib import Path

MOD_DIR = Path.home() / ".local" / "share" / "AconteseAMDLegacy" / "app" / "AconteseAMDLegacy" / "engine" / "amd" / "mods" / "scripts" / "01_gamer_bunker_br"
CMD_FILE = MOD_DIR / "spotify_cmd.txt"
NOW_FILE = MOD_DIR / "spotify_now.txt"
LOCK_FILE = Path("/tmp/gbbr_spotify_bridge.lock")


def list_mpris_players() -> list[str]:
    try:
        out = subprocess.check_output(
            [
                "dbus-send", "--session", "--dest=org.freedesktop.DBus",
                "--type=method_call", "--print-reply",
                "/org/freedesktop/DBus", "org.freedesktop.DBus.ListNames",
            ],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1.5,
        )
        players = re.findall(r'"(org\.mpris\.MediaPlayer2\.[^"]+)"', out)
        # Prioriza Spotify primeiro, depois navegadores (Spotify Web / YouTube Music), depois outros
        players.sort(key=lambda n: (0 if "spotify" in n.lower() else (1 if any(b in n.lower() for b in ("chrom", "brave", "firefox", "edge", "opera", "vivaldi")) else 2), n))
        return players
    except Exception:
        return []


def dbus_player_call(dest: str, method: str) -> bool:
    try:
        subprocess.run(
            [
                "dbus-send", "--session", f"--dest={dest}",
                "--type=method_call", "/org/mpris/MediaPlayer2",
                f"org.mpris.MediaPlayer2.Player.{method}",
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=1.5,
            check=False,
        )
        return True
    except Exception:
        return False


def dbus_get_prop(dest: str, prop: str) -> str:
    try:
        return subprocess.check_output(
            [
                "dbus-send", "--session", f"--dest={dest}",
                "--type=method_call", "--print-reply",
                "/org/mpris/MediaPlayer2", "org.freedesktop.DBus.Properties.Get",
                "string:org.mpris.MediaPlayer2.Player", f"string:{prop}",
            ],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1.5,
        )
    except Exception:
        return ""


def dbus_set_volume(dest: str, delta: float) -> bool:
    raw = dbus_get_prop(dest, "Volume")
    m = re.search(r"double\s+([0-9.]+)", raw)
    cur = float(m.group(1)) if m else 0.7
    nxt = max(0.05, min(1.0, round(cur + delta, 2)))
    try:
        subprocess.run(
            [
                "dbus-send", "--session", f"--dest={dest}",
                "--type=method_call", "/org/mpris/MediaPlayer2",
                "org.freedesktop.DBus.Properties.Set",
                "string:org.mpris.MediaPlayer2.Player", "string:Volume",
                f"variant:double:{nxt:.2f}",
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=1.5,
            check=False,
        )
        return True
    except Exception:
        return False


def get_now_playing(players: list[str] | None = None) -> tuple[str, str]:
    plist = players if players is not None else list_mpris_players()
    if not plist:
        return ("OFF", "Nenhum Spotify ou navegador tocando musica")
    dest = plist[0]
    st_raw = dbus_get_prop(dest, "PlaybackStatus")
    m_st = re.search(r'string\s+"([^"]+)"', st_raw)
    status = m_st.group(1) if m_st else "Playing"

    meta = dbus_get_prop(dest, "Metadata")
    title = ""
    artist = ""
    m_t = re.search(r'"xesam:title"\s+variant\s+string\s+"([^"]*)"', meta, re.S)
    if m_t:
        title = m_t.group(1).strip()
    m_a = re.search(r'"xesam:artist"\s+variant\s+array\s*\[\s*string\s+"([^"]*)"', meta, re.S)
    if m_a:
        artist = m_a.group(1).strip()

    if artist and title:
        label = f"{artist} - {title}"
    elif title:
        label = title
    else:
        short = dest.split(".")[-1]
        label = f"Conectado ({short})"
    return (status, label)


def execute_media_cmd(cmd: str) -> tuple[bool, str]:
    cmd = cmd.strip().lower()
    if cmd == "open_web":
        subprocess.Popen(["xdg-open", "https://open.spotify.com"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return True, "Abrindo Spotify Web no navegador..."

    players = list_mpris_players()
    if not players:
        # Fallback: tecla de midia via xdotool se existir
        key_map = {
            "playpause": "XF86AudioPlay",
            "next": "XF86AudioNext",
            "prev": "XF86AudioPrev",
            "vol_up": "XF86AudioRaiseVolume",
            "vol_down": "XF86AudioLowerVolume",
        }
        if cmd in key_map:
            try:
                subprocess.run(["xdotool", "key", key_map[cmd]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=1.5)
                return True, f"Comando enviado ({cmd})"
            except Exception:
                pass
        return False, "Abra o Spotify (App ou open.spotify.com) primeiro!"

    dest = players[0]
    if cmd == "playpause":
        dbus_player_call(dest, "PlayPause")
    elif cmd == "next":
        dbus_player_call(dest, "Next")
    elif cmd == "prev":
        dbus_player_call(dest, "Previous")
    elif cmd == "vol_up":
        dbus_set_volume(dest, 0.10)
    elif cmd == "vol_down":
        dbus_set_volume(dest, -0.10)
    elif cmd == "status":
        pass

    time.sleep(0.12)
    st, label = get_now_playing(players)
    try:
        NOW_FILE.parent.mkdir(parents=True, exist_ok=True)
        NOW_FILE.write_text(f"{st}|{label}\n", encoding="utf-8")
    except Exception:
        pass
    return True, f"{st}|{label}"


def main():
    # Garante instancia unica em background
    lock_fp = LOCK_FILE.open("w")
    try:
        fcntl.flock(lock_fp.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        sys.exit(0)

    print(f"[GBBR Spotify Bridge] Ativo! Monitorando {CMD_FILE}", flush=True)
    last_raw = ""
    if CMD_FILE.exists():
        try:
            last_raw = CMD_FILE.read_text(encoding="utf-8", errors="ignore").strip()
        except Exception:
            pass
    last_poll = 0.0

    while True:
        try:
            if CMD_FILE.exists():
                raw = CMD_FILE.read_text(encoding="utf-8", errors="ignore").strip()
                if raw and raw != last_raw:
                    last_raw = raw
                    cmd = raw.split("|", 1)[0].strip()
                    ok, msg = execute_media_cmd(cmd)
                    print(f"[Spotify] {cmd} -> {msg}", flush=True)

            now = time.monotonic()
            if now - last_poll >= 2.0:
                last_poll = now
                st, label = get_now_playing()
                try:
                    NOW_FILE.parent.mkdir(parents=True, exist_ok=True)
                    NOW_FILE.write_text(f"{st}|{label}\n", encoding="utf-8")
                except Exception:
                    pass
        except Exception:
            pass
        time.sleep(0.15)


if __name__ == "__main__":
    main()
