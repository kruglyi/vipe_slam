#!/usr/bin/env bash
set -euo pipefail

# 09_export_gaussian_splat.sh
# Export Gaussian splat from a Nerfstudio config.yml.
#
# Example:
#   bash scripts/09_export_gaussian_splat.sh --load-config outputs/.../config.yml --out-dir exports/splat

LOAD_CONFIG=""
OUT_DIR="exports/splat"

usage() {
  echo "Usage: $0 --load-config path/to/config.yml [--out-dir DIR]"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --load-config) LOAD_CONFIG="$2"; shift 2 ;;
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown arg: $1"; usage; exit 1 ;;
  esac
done

if [[ -z "$LOAD_CONFIG" ]]; then
  echo "ERROR: --load-config is required"
  usage
  exit 1
fi

if [[ ! -f "$LOAD_CONFIG" ]]; then
  echo "ERROR: config not found: $LOAD_CONFIG"
  exit 1
fi

mkdir -p "$OUT_DIR"

echo "[Nerfstudio] Exporting gaussian splat to: $OUT_DIR"
ns-export gaussian-splat --load-config "$LOAD_CONFIG" --output-dir "$OUT_DIR"

echo "✅ Export complete: $OUT_DIR"
