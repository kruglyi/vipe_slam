#!/usr/bin/env bash
set -euo pipefail

# 08_render_camera_path.sh
# Render a nerfstudio camera path JSON to MP4.
#
# Example:
#   bash scripts/08_render_camera_path.sh \
#     --load-config outputs/scene_small/splatfacto/<timestamp>/config.yml \
#     --camera-path vipe_results_colmap/scene_small/camera_paths/<path>.json \
#     --out renders/demo.mp4

LOAD_CONFIG=""
CAMERA_PATH=""
OUT="renders/demo.mp4"

usage() {
  echo "Usage: $0 --load-config path/to/config.yml --camera-path path/to/path.json [--out out.mp4]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --load-config) LOAD_CONFIG="$2"; shift 2 ;;
    --camera-path) CAMERA_PATH="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if [[ -z "$LOAD_CONFIG" || -z "$CAMERA_PATH" ]]; then
  echo "ERROR: --load-config and --camera-path are required"
  usage
  exit 1
fi

if [[ ! -f "$LOAD_CONFIG" ]]; then
  echo "ERROR: config not found: $LOAD_CONFIG"
  exit 1
fi
if [[ ! -f "$CAMERA_PATH" ]]; then
  echo "ERROR: camera path not found: $CAMERA_PATH"
  exit 1
fi

mkdir -p "$(dirname "$OUT")"

echo "[Nerfstudio] Rendering camera path..."
ns-render camera-path \
  --load-config "$LOAD_CONFIG" \
  --camera-path-filename "$CAMERA_PATH" \
  --output-path "$OUT"

echo "✅ Rendered: $OUT"
