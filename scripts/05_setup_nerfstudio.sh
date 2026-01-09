#!/usr/bin/env bash
set -euo pipefail

# 05_setup_nerfstudio.sh
# Create a dedicated conda env for Nerfstudio and install it.
# Intended for Ubuntu/WSL.

if ! command -v conda >/dev/null 2>&1; then
  echo "ERROR: conda not found. Install Miniconda first (or run scripts/01_setup_vipe.sh once)."
  exit 1
fi

# shellcheck disable=SC1090
source "$(conda info --base)/etc/profile.d/conda.sh"

echo "[Nerfstudio] Creating env nerfstudio (python=3.10) ..."
conda create -n nerfstudio python=3.10 -y || true

echo "[Nerfstudio] Activating env nerfstudio ..."
conda activate nerfstudio

echo "[Nerfstudio] Installing nerfstudio ..."
pip install --upgrade pip
pip install nerfstudio
ns-install-cli

echo "✅ Nerfstudio installed."
echo "Next: conda activate nerfstudio"
