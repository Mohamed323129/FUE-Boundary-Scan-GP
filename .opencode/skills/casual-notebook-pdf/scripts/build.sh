#!/usr/bin/env bash
# usage: build.sh <notes.md> <out.pdf> "<Title>" ["<Subtitle>"]
# Runs md2notebook.py inside the project's python venv (~/.venvs/gp).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
VENV="${GP_VENV:-$HOME/.venvs/gp}"
if [ ! -f "$VENV/bin/activate" ]; then
  echo "venv not found at $VENV. Run the setup steps in the environment guide first." >&2
  exit 2
fi
source "$VENV/bin/activate"
mkdir -p "$(dirname "$2")"
python "$HERE/md2notebook.py" "$1" "$2" --title "$3" --subtitle "${4:-}"
