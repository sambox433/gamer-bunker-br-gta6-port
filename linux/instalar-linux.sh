#!/usr/bin/env bash
set -e
echo "====================================================="
echo "   GAMER BUNKER BR v5.2 - Instalador Linux (GTA VI)"
echo "   Motor v5.2 (Base 1.20 + Patches) + Mod Menu F4 + Auto-Update"
echo "   YouTube: https://www.youtube.com/@GAMER-BUNKER-BR"
echo "   LivePix: https://livepix.gg/gamerbunkerbr"
echo "====================================================="
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_BASE="$HOME/.local/share/AconteseAMDLegacy/app"
MOTOR_DIR="$HOME/.local/share/AconteseAMDLegacy/motor"
LAUNCHER_DIR="$HOME/.local/share/BunkerBRLauncher"
TOML_FILE="$APP_BASE/AconteseAMDLegacy/AconteseAMDLegacy-linux.toml"
STATE_FILE="$LAUNCHER_DIR/state.json"

# Detecta pasta do jogo já configurada anteriormente (reinstalação / upgrade)
DEFAULT_GAME=""
if [ -f "$STATE_FILE" ] || [ -f "$TOML_FILE" ]; then
  DEFAULT_GAME="$(python3 - "$STATE_FILE" "$TOML_FILE" <<'PY'
import json, re, sys
from pathlib import Path

def norm(raw):
    if not raw:
        return ""
    s = str(raw).strip().strip('"').strip("'").rstrip("/")
    if not s or s == "__GAME_DIR__":
        return ""
    p = Path(s).expanduser()
    if (p / "game_scarlett_master.exe").is_file():
        return str(p)
    if (p / "Game" / "game_scarlett_master.exe").is_file():
        return str(p / "Game")
    return ""

st_p, tm_p = Path(sys.argv[1]), Path(sys.argv[2])
if st_p.is_file():
    try:
        gd = norm(json.loads(st_p.read_text(encoding="utf-8")).get("game_dir", ""))
        if gd:
            print(gd)
            raise SystemExit(0)
    except Exception:
        pass
if tm_p.is_file():
    try:
        txt = tm_p.read_text(encoding="utf-8", errors="ignore")
        m = re.search(r'^\s*game_dir\s*=\s*["\']([^"\']*)["\']', txt, flags=re.M)
        if m:
            gd = norm(m.group(1))
            if gd:
                print(gd)
    except Exception:
        pass
PY
)"
fi

if [ -n "$DEFAULT_GAME" ]; then
  read -rp "Pasta 'Game' do GTA VI [Enter para manter: $DEFAULT_GAME]: " GAME_PATH
  GAME_PATH="${GAME_PATH:-$DEFAULT_GAME}"
else
  read -rp "Informe o caminho completo da pasta 'Game' do GTA VI (ex: $HOME/Games/GTA 6/Game): " GAME_PATH
fi

# Remove aspas ao redor e barras finais
GAME_PATH="${GAME_PATH#\"}"
GAME_PATH="${GAME_PATH%\"}"
GAME_PATH="${GAME_PATH#\'}"
GAME_PATH="${GAME_PATH%\'}"
while [ "${#GAME_PATH}" -gt 1 ] && [ "${GAME_PATH%/}" != "$GAME_PATH" ]; do
  GAME_PATH="${GAME_PATH%/}"
done

# Aceita tanto a pasta raiz quanto a subpasta Game
if [ ! -f "$GAME_PATH/game_scarlett_master.exe" ] && [ -f "$GAME_PATH/Game/game_scarlett_master.exe" ]; then
  GAME_PATH="$GAME_PATH/Game"
fi

if [ ! -d "$GAME_PATH" ] || [ ! -f "$GAME_PATH/game_scarlett_master.exe" ]; then
  echo "ERRO: Nao encontrei 'game_scarlett_master.exe' em: $GAME_PATH"
  echo "Informe a pasta 'Game' do seu GTA VI (ou a pasta mae que contem 'Game/game_scarlett_master.exe')."
  exit 1
fi

echo "[1/4] Copiando Motor v5.2 (larp.exe), Mod Menu F4 + Spotify e Celular do Jason..."
mkdir -p "$APP_BASE/AconteseAMDLegacy" "$MOTOR_DIR" "$LAUNCHER_DIR" "$HOME/.local/share/applications"

# Preserva saves e settings.ini existentes em reinstalacoes/atualizacoes
BACKUP_DIR=""
DATA_795="$APP_BASE/AconteseAMDLegacy/data/7952987A"
if [ -d "$DATA_795" ]; then
  BACKUP_DIR="$(mktemp -d /tmp/gbbr_save_bak_XXXXXX)"
  [ -d "$DATA_795/saves" ] && cp -a "$DATA_795/saves" "$BACKUP_DIR/saves"
  [ -f "$DATA_795/settings.ini" ] && cp -a "$DATA_795/settings.ini" "$BACKUP_DIR/settings.ini"
fi

cp -a "$SCRIPT_DIR/engine_pack/"* "$APP_BASE/"
cp -a "$SCRIPT_DIR/launcher/"* "$LAUNCHER_DIR/"

if [ -n "$BACKUP_DIR" ]; then
  mkdir -p "$DATA_795"
  [ -d "$BACKUP_DIR/saves" ] && { rm -rf "$DATA_795/saves"; cp -a "$BACKUP_DIR/saves" "$DATA_795/saves"; }
  [ -f "$BACKUP_DIR/settings.ini" ] && cp -a "$BACKUP_DIR/settings.ini" "$DATA_795/settings.ini"
  rm -rf "$BACKUP_DIR"
fi

ln -sf "$APP_BASE/AconteseAMDLegacy/engine/amd/larp.exe" "$MOTOR_DIR/larp.exe"
ln -sfn "$APP_BASE/AconteseAMDLegacy/engine/amd/mods" "$MOTOR_DIR/mods"
chmod +x "$APP_BASE/AconteseAMDLegacy-linux" "$LAUNCHER_DIR/bunker_br_launcher.py" "$LAUNCHER_DIR/companion_phone.py" "$LAUNCHER_DIR/show_phone_qr.py" "$LAUNCHER_DIR/spotify_bridge.py"

echo "[2/4] Configurando caminhos portateis para seu usuario ($HOME)..."
python3 - "$GAME_PATH" "$LAUNCHER_DIR/bunker_br_launcher.py" "$TOML_FILE" "$STATE_FILE" "$HOME" <<'PY'
import json, re, sys
from pathlib import Path

game_path = sys.argv[1]
launcher_py = Path(sys.argv[2])
toml_file = Path(sys.argv[3])
state_file = Path(sys.argv[4])
home_dir = sys.argv[5]

# Atualiza bunker_br_launcher.py com GAME_DIR exato (seguro para espacos, &, | e parenteses)
txt = launcher_py.read_text(encoding="utf-8")
txt = txt.replace("__GAME_DIR__", game_path)
txt = re.sub(
    r'^GAME_DIR\s*=\s*Path\([^\n]*\)$',
    f"GAME_DIR = Path({repr(game_path)})",
    txt,
    flags=re.M,
)
txt = txt.replace("/home/sambox", home_dir)
launcher_py.write_text(txt, encoding="utf-8")

# Atualiza AconteseAMDLegacy-linux.toml
if toml_file.is_file():
    ttxt = toml_file.read_text(encoding="utf-8")
    gjson = json.dumps(game_path)
    if "__GAME_DIR__" in ttxt:
        ttxt = ttxt.replace('"__GAME_DIR__"', gjson).replace("__GAME_DIR__", game_path)
    elif re.search(r'^\s*game_dir\s*=', ttxt, flags=re.M):
        ttxt = re.sub(r'^(\s*game_dir\s*=\s*).*$', lambda m: f"{m.group(1)}{gjson}", ttxt, count=1, flags=re.M)
    else:
        ttxt = f"game_dir = {gjson}\n" + ttxt
    toml_file.write_text(ttxt, encoding="utf-8")

# Salva game_dir tambem no state.json
state = {}
if state_file.is_file():
    try:
        state = json.loads(state_file.read_text(encoding="utf-8"))
    except Exception:
        state = {}
state["game_dir"] = game_path
state_file.write_text(json.dumps(state, indent=2, ensure_ascii=False), encoding="utf-8")
PY

echo "[3/4] Criando atalhos 'Gamer Bunker BR' e 'Celular do Jason (QR)'..."
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
mkdir -p "$DESKTOP_DIR"

cat > "$HOME/.local/share/applications/gamer-bunker-br.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Gamer Bunker BR
Comment=Gamer Bunker BR v5.2 — Radio Spotify F4 + F10 Janela Central + Auto-Update GTA VI (@GAMER-BUNKER-BR)
Exec=/usr/bin/python3 $LAUNCHER_DIR/bunker_br_launcher.py
Path=$LAUNCHER_DIR
Icon=$LAUNCHER_DIR/bunker-br-icon.svg
Categories=Game;
Terminal=false
EOF
cp "$HOME/.local/share/applications/gamer-bunker-br.desktop" "$DESKTOP_DIR/Gamer Bunker BR.desktop"
chmod +x "$HOME/.local/share/applications/gamer-bunker-br.desktop" "$DESKTOP_DIR/Gamer Bunker BR.desktop"

cat > "$HOME/.local/share/applications/celular-do-jason.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Celular do Jason (QR)
Comment=Espelhe e controle o Celular do Jason no seu smartphone via QR Code (Gamer Bunker BR)
Exec=/usr/bin/python3 $LAUNCHER_DIR/show_phone_qr.py
Path=$LAUNCHER_DIR
Icon=$LAUNCHER_DIR/bunker-br-icon.svg
Categories=Game;Utility;
Terminal=false
EOF
cp "$HOME/.local/share/applications/celular-do-jason.desktop" "$DESKTOP_DIR/Celular do Jason (QR).desktop"
chmod +x "$HOME/.local/share/applications/celular-do-jason.desktop" "$DESKTOP_DIR/Celular do Jason (QR).desktop"

echo "[4/4] Aplicando perfil inicial Gamer Bunker BR v5.2..."
/usr/bin/python3 "$LAUNCHER_DIR/bunker_br_launcher.py" --apply || true
echo ""
echo "Instalacao concluida! Pasta do jogo: $GAME_PATH"
echo "Abra 'Gamer Bunker BR' e 'Celular do Jason (QR)' na Area de Trabalho."
