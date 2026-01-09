#!/usr/bin/env bash
set -euo pipefail

# 03_run_vipe.sh
# Run VIPE inference on an MP4, optionally saving a SLAM map for better 3D consistency.
#
# Examples:
#   bash scripts/03_run_vipe.sh --video data/scene_small.mp4
#   bash scripts/03_run_vipe.sh --video data/scene_small.mp4 --save-slam-map

VIDEO=""
SAVE_SLAM_MAP="false"

usage() {
  echo "Usage: $0 --video path/to/video.mp4 [--save-slam-map]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --video) VIDEO="$2"; shift 2 ;;
    --save-slam-map) SAVE_SLAM_MAP="true"; shift 1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if [[ -z "$VIDEO" ]]; then
  echo "ERROR: --video is required"
  usage
  exit 1
fi

if [[ ! -f "$VIDEO" ]]; then
  echo "ERROR: video not found: $VIDEO"
  exit 1
fi

if [[ "$SAVE_SLAM_MAP" == "true" ]]; then
  echo "[VIPE] Running with pipeline.output.save_slam_map=true ..."
  python run.py \
    pipeline=default \
    streams=raw_mp4_stream \
    streams.base_path="$VIDEO" \
    pipeline.output.save_slam_map=true
else
  echo "[VIPE] Running: vipe infer $VIDEO"
  vipe infer "$VIDEO"
fi

echo "✅ VIPE inference done. Results should be in ./vipe_results/"
