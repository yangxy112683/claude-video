#!/usr/bin/env bash
#
# Cloud Agent install for the claude-video / watch skill.
#
# Idempotent repository bootstrap:
#   - system deps: ffmpeg (runtime + tests), python3-venv/pip (to build the venv)
#   - a .venv with pytest (dev/test) and yt-dlp (skill runtime)
#   - yt-dlp exposed on PATH so the skill's shutil.which("yt-dlp") resolves it
#
# Safe to re-run: apt install, venv creation, pip install, and the symlink are
# all convergent and never clobber existing state.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends ffmpeg python3-venv python3-pip

python3 -m venv .venv
.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install pytest yt-dlp

# The skill invokes `yt-dlp` as a binary resolved via PATH (shutil.which), so
# link the venv's copy into a directory that is already on PATH.
sudo ln -sf "$REPO_ROOT/.venv/bin/yt-dlp" /usr/local/bin/yt-dlp

echo "[install] done. python=$(python3 --version 2>&1) ffmpeg=$(ffmpeg -version | head -1) yt-dlp=$(yt-dlp --version) pytest=$(.venv/bin/pytest --version)"
