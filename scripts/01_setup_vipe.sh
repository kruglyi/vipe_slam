#!/usr/bin/env bash
set -euo pipefail

# 01_setup_vipe.sh
# Installs Miniconda (if missing), creates the VIPE conda env, and installs VIPE deps.
# Run from the VIPE repo root.

MINICONDA_URL="https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh"
MINICONDA_SH="Miniconda3-latest-Linux-x86_64.sh"
ENV_FILE="envs/base.yml"
REQ_FILE="envs/requirements.txt"
TORCH_WHL_INDEX="https://download.pytorch.org/whl/cu128"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: $ENV_FILE not found. Run this script from the VIPE repo root."
  exit 1
fi

if ! command -v conda >/dev/null 2>&1; then
  echo "[VIPE] conda not found. Installing Miniconda..."
  wget -O "$MINICONDA_SH" "$MINICONDA_URL"
  bash "$MINICONDA_SH" -b
  # shellcheck disable=SC1090
  source "$HOME/miniconda3/etc/profile.d/conda.sh"
  conda init || true
else
  # shellcheck disable=SC1090
  source "$(conda info --base)/etc/profile.d/conda.sh"
fi

echo "[VIPE] Creating conda env from $ENV_FILE ..."
conda env create -f "$ENV_FILE" || true

echo "[VIPE] Activating env: vipe"
conda activate vipe

if [[ -f "$REQ_FILE" ]]; then
  echo "[VIPE] Installing pip requirements from $REQ_FILE ..."
  pip install -r "$REQ_FILE" --extra-index-url "$TORCH_WHL_INDEX"
else
  echo "ERROR: $REQ_FILE not found."
  exit 1
fi

echo "[VIPE] Installing VIPE editable (may take time / RAM)..."
pip install --no-build-isolation -e .

echo
echo "✅ VIPE environment ready."
echo "Next:"
echo "  conda activate vipe"
echo "  vipe --help"
