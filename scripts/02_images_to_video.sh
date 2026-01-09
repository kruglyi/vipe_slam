#!/usr/bin/env bash
set -euo pipefail

# 02_images_to_video.sh
# Convert a folder of images (already at 1fps cadence) into an MP4 at exact 1 fps using ffconcat.
# Example:
#   bash scripts/02_images_to_video.sh --pattern "dji_*_v.jpg" --out scene_small.mp4 --preset small

PATTERN="dji_*_v.jpg"
OUT="scene.mp4"
PRESET="small"
FPS="1"

usage() {
  echo "Usage: $0 [--pattern GLOB] [--out FILE.mp4] [--preset none|small|pad2000x1500] [--fps N]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --pattern) PATTERN="$2"; shift 2 ;;
    --out) OUT="$2"; shift 2 ;;
    --preset) PRESET="$2"; shift 2 ;;
    --fps) FPS="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "ERROR: ffmpeg not found. Install it first (sudo apt-get install -y ffmpeg)."
  exit 1
fi

# Collect files in sorted order (by filename)
mapfile -t files < <(ls -1 ${PATTERN} 2>/dev/null | sort || true)
if [[ ${#files[@]} -eq 0 ]]; then
  echo "ERROR: No files found for pattern: ${PATTERN}"
  exit 1
fi

LIST_FILE="list.txt"
echo "ffconcat version 1.0" > "${LIST_FILE}"
for ((i=0; i<${#files[@]}; i++)); do
  f="${files[$i]}"
  # Use absolute path to avoid ffmpeg working-dir surprises
  abs="$(python3 -c "import os; print(os.path.abspath('${f}'))")"
  echo "file '${abs}'" >> "${LIST_FILE}"
  if [[ $i -lt $((${#files[@]}-1)) ]]; then
    echo "duration 1" >> "${LIST_FILE}"
  fi
done

case "${PRESET}" in
  none) VF="fps=${FPS}" ;;
  small) VF="scale=1600:-2,fps=${FPS},scale=trunc(iw/2)*2:trunc(ih/2)*2" ;;
  pad2000x1500) VF="fps=${FPS},scale=2000:1500:force_original_aspect_ratio=decrease,pad=2000:1500:(ow-iw)/2:(oh-ih)/2" ;;
  *) echo "ERROR: Unknown preset: ${PRESET}"; exit 1 ;;
esac

echo "Creating ${OUT} from ${#files[@]} images @ ${FPS}fps (preset=${PRESET})..."
ffmpeg -hide_banner -y -safe 0 -i "${LIST_FILE}" -vf "${VF}" -c:v libx264 -pix_fmt yuv420p "${OUT}"
echo "✅ Done: ${OUT}"
