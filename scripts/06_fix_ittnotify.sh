#!/usr/bin/env bash
set -euo pipefail

# 06_fix_ittnotify.sh
# Workaround for libittnotify missing symbols (no-op stubs) sometimes required by PyTorch CPU libs.
# Run with conda env "nerfstudio" activated.

if [[ -z "${CONDA_PREFIX:-}" ]]; then
  echo "ERROR: CONDA_PREFIX not set. Activate your conda env first:"
  echo "  conda activate nerfstudio"
  exit 1
fi

echo "[ITT] Installing build tools (if needed) ..."
sudo apt-get update
sudo apt-get install -y build-essential

mkdir -p "$CONDA_PREFIX/lib"

cat > "$CONDA_PREFIX/lib/itt_stub.c" <<'EOF'
#ifdef __cplusplus
extern "C" {
#endif

// Minimal ITT API stubs so libtorch_cpu.so can resolve symbols.
// These are no-ops; safe unless you actually use VTune/ITT profiling.

int iJIT_NotifyEvent(int event_type, void* data) { (void)event_type; (void)data; return 0; }
int iJIT_NotifyEventW(int event_type, void* data) { (void)event_type; (void)data; return 0; }

int iJIT_IsProfilingActive(void) { return 0; }

unsigned int iJIT_GetNewMethodID(void) { return 1; }
unsigned int iJIT_GetNewMethodIDEx(void) { return 1; }

// Extra common symbol names sometimes referenced
void iJIT_NotifyEventStr(void) {}
void iJIT_NotifyEventEx(void) {}

#ifdef __cplusplus
}
#endif
EOF

echo "[ITT] Building stub libittnotify.so ..."
gcc -shared -fPIC -O2 -o "$CONDA_PREFIX/lib/libittnotify.so" "$CONDA_PREFIX/lib/itt_stub.c"
ls -l "$CONDA_PREFIX/lib/libittnotify.so"

mkdir -p "$CONDA_PREFIX/etc/conda/activate.d" "$CONDA_PREFIX/etc/conda/deactivate.d"

cat > "$CONDA_PREFIX/etc/conda/activate.d/itt_preload.sh" <<EOF
export _OLD_LD_PRELOAD="\${LD_PRELOAD:-}"
export LD_PRELOAD="$CONDA_PREFIX/lib/libittnotify.so\${LD_PRELOAD:+:\$LD_PRELOAD}"
EOF

cat > "$CONDA_PREFIX/etc/conda/deactivate.d/itt_preload.sh" <<'EOF'
export LD_PRELOAD="$_OLD_LD_PRELOAD"
unset _OLD_LD_PRELOAD
EOF

echo "✅ ITT workaround installed."
echo "Re-activate the env:"
echo "  conda deactivate && conda activate nerfstudio"
