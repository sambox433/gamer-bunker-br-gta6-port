#!/usr/bin/env bash
set -e
echo "====================================================="
echo "   GAMER BUNKER BR v5.3 - Instalador Linux (GTA VI)"
echo "   Motor v5.0 (Base 1.20 + Patches) + Mod Menu F4 + Auto-Update"
echo "   YouTube: https://www.youtube.com/@GAMER-BUNKER-BR"
echo "   LivePix: https://livepix.gg/gamerbunkerbr"
echo "====================================================="
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_BASE="$HOME/.local/share/AconteseAMDLegacy/app"
MOTOR_DIR="$HOME/.local/share/AconteseAMDLegacy/motor"
LAUNCHER_DIR="$HOME/.local/share/BunkerBRLauncher"

read -rp "Informe o caminho completo da pasta 'Game' do GTA VI (ex: $HOME/Games/GTA 6/Game): " GAME_PATH
if [ ! -d "$GAME_PATH" ]; then
  echo "ERRO: Pasta nao encontrada: $GAME_PATH"
  exit 1
fi

echo "[1/4] Copiando Motor v5.3 (larp.exe), Mod Menu F4 + Spotify e Celular do Jason..."
mkdir -p "$APP_BASE/AconteseAMDLegacy" "$MOTOR_DIR" "$LAUNCHER_DIR" "$HOME/.local/share/applications"
cp -a "$SCRIPT_DIR/engine_pack/"* "$APP_BASE/"
cp -a "$SCRIPT_DIR/launcher/"* "$LAUNCHER_DIR/"
ln -sf "$APP_BASE/AconteseAMDLegacy/engine/amd/larp.exe" "$MOTOR_DIR/larp.exe"
ln -sfn "$APP_BASE/AconteseAMDLegacy/engine/amd/mods" "$MOTOR_DIR/mods"
chmod +x "$APP_BASE/AconteseAMDLegacy-linux" "$LAUNCHER_DIR/bunker_br_launcher.py" "$LAUNCHER_DIR/companion_phone.py" "$LAUNCHER_DIR/show_phone_qr.py" "$LAUNCHER_DIR/spotify_bridge.py"

echo "[2/4] Configurando caminhos portateis para seu usuario ($HOME)..."
sed -i "s|__GAME_DIR__|$GAME_PATH|g" "$LAUNCHER_DIR/bunker_br_launcher.py" "$APP_BASE/AconteseAMDLegacy/AconteseAMDLegacy-linux.toml"
sed -i "s|/home/sambox|$HOME|g" "$LAUNCHER_DIR/bunker_br_launcher.py" "$LAUNCHER_DIR/companion_phone.py" "$LAUNCHER_DIR/show_phone_qr.py" "$LAUNCHER_DIR/spotify_bridge.py"

echo "[3/4] Criando atalhos 'Gamer Bunker BR' e 'Celular do Jason (QR)'..."
DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
mkdir -p "$DESKTOP_DIR"

cat > "$HOME/.local/share/applications/gamer-bunker-br.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Gamer Bunker BR
Comment=Gamer Bunker BR v5.3 — Radio Spotify F4 + F10 Janela Central + Auto-Update GTA VI (@GAMER-BUNKER-BR)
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

echo "[4/4] Aplicando perfil inicial Gamer Bunker BR v5.3..."
/usr/bin/python3 "$LAUNCHER_DIR/bunker_br_launcher.py" --apply || true
echo ""
echo "Instalacao concluida! Abra 'Gamer Bunker BR' e 'Celular do Jason (QR)' na Area de Trabalho."
