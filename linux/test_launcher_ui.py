#!/usr/bin/env python3
"""Run the GTK control suite inside the compiled native launcher ELF."""

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
NATIVE_BIN = Path(os.environ.get("GBBR_BIN", ROOT / "dist/gamer-bunker-br"))


def main():
    if not NATIVE_BIN.is_file() or not os.access(NATIVE_BIN, os.X_OK):
        raise SystemExit(f"Native launcher not found/executable: {NATIVE_BIN}")

    with tempfile.TemporaryDirectory(prefix="gbbr-native-ui-test-") as temp:
        root = Path(temp)
        home = root / "home"
        game_a = root / "game-a" / "Game"
        game_b = root / "game-b" / "Game"
        game_a.mkdir(parents=True)
        game_b.mkdir(parents=True)
        (game_a / "game_scarlett_master.exe").touch()
        (game_b / "game_scarlett_master.exe").touch()

        state = home / ".local/share/BunkerBRLauncher/state.json"
        state.parent.mkdir(parents=True)
        state.write_text(
            json.dumps({"profile": "fluido", "game_dir": str(game_a)}),
            encoding="utf-8",
        )

        env = os.environ.copy()
        env["HOME"] = str(home)
        result = subprocess.run(
            [str(NATIVE_BIN), "--ui-self-test", str(game_b)],
            env=env,
            text=True,
            capture_output=True,
            timeout=60,
        )
        print(result.stdout, end="")
        if result.stderr:
            print(result.stderr, end="", file=sys.stderr)
        if result.returncode:
            raise SystemExit(f"Native UI test failed (exit {result.returncode}).")


if __name__ == "__main__":
    main()
