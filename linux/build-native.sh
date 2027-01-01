#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON="${PYTHON:-python3}"
OUT_DIR="${OUT_DIR:-$ROOT/dist}"
BUILD_DIR="${BUILD_DIR:-$ROOT/build/pyinstaller}"

if ! command -v "$PYTHON" >/dev/null 2>&1; then
  echo "Erro: Python 3 não encontrado." >&2
  exit 1
fi

"$PYTHON" - <<'PY'
import sys
if sys.version_info < (3, 10):
    raise SystemExit("Erro: é necessário Python 3.10 ou superior.")
try:
    import PyInstaller
except ImportError:
    raise SystemExit(
        "Erro: PyInstaller não instalado. Rode: python3 -m pip install --user pyinstaller"
    )
PY

mkdir -p "$OUT_DIR" "$BUILD_DIR"
"$PYTHON" -m PyInstaller \
  --noconfirm \
  --clean \
  --onefile \
  --name gamer-bunker-br \
  --distpath "$OUT_DIR" \
  --workpath "$BUILD_DIR" \
  --specpath "$BUILD_DIR" \
  "$ROOT/linux/bunker_br_launcher.py"

chmod 755 "$OUT_DIR/gamer-bunker-br"
echo "Binário Linux x86_64 criado: $OUT_DIR/gamer-bunker-br"
file "$OUT_DIR/gamer-bunker-br"
