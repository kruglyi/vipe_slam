#!/usr/bin/env bash
set -euo pipefail

# 07_train_splatfacto.sh
# Train Nerfstudio splatfacto on a COLMAP dataset.
#
# Example:
#   bash scripts/07_train_splatfacto.sh --data vipe_results_colmap/scene_small --downscale 2

DATA=""
DOWNSCALE="2"

usage() {
  echo "Usage: $0 --data path/to/colmap_scene_dir [--downscale N]"
  echo "Example data dir: vipe_results_colmap/scene_small"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --data) DATA="$2"; shift 2 ;;
    --downscale) DOWNSCALE="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if [[ -z "$DATA" ]]; then
  echo "ERROR: --data is required"
  usage
  exit 1
fi

if [[ ! -d "$DATA" ]]; then
  echo "ERROR: data dir not found: $DATA"
  exit 1
fi

echo "[Nerfstudio] Training splatfacto on: $DATA (downscale=$DOWNSCALE)"
ns-train splatfacto --data "$DATA" colmap --downscale-factor "$DOWNSCALE"

echo "✅ Training started. Follow the logs for the output path and config.yml."
