#!/usr/bin/env bash
set -euo pipefail

# 04_vipe_to_colmap.sh
# Convert VIPE results to COLMAP format (for Nerfstudio).
#
# Example:
#   bash scripts/04_vipe_to_colmap.sh --vipe-results vipe_results --use-slam-map

VIPE_RESULTS="vipe_results"
USE_SLAM_MAP="false"

usage() {
  echo "Usage: $0 [--vipe-results PATH] [--use-slam-map]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --vipe-results) VIPE_RESULTS="$2"; shift 2 ;;
    --use-slam-map) USE_SLAM_MAP="true"; shift 1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if [[ ! -d "$VIPE_RESULTS" ]]; then
  echo "ERROR: VIPE results dir not found: $VIPE_RESULTS"
  exit 1
fi

ARGS=(--use_slam_map "$VIPE_RESULTS")
if [[ "$USE_SLAM_MAP" != "true" ]]; then
  # If not using SLAM map, remove flag (script expects it explicitly)
  ARGS=("$VIPE_RESULTS")
fi

if [[ "$USE_SLAM_MAP" == "true" ]]; then
  python scripts/vipe_to_colmap.py --use_slam_map "$VIPE_RESULTS"
else
  python scripts/vipe_to_colmap.py "$VIPE_RESULTS"
fi

echo "✅ Converted. Look for ./vipe_results_colmap/"
