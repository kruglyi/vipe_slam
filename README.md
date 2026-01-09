# VIPE → Gaussian Splatting (Nerfstudio) Demo Pipeline

This repository documents an end-to-end pipeline to:
1) run **VIPE** on an input sequence,
2) convert VIPE outputs to **COLMAP** format,
3) train a **Gaussian Splatting** model with **Nerfstudio (splatfacto)**,
4) render a short camera trajectory video, and
5) export the final Gaussian Splatting representation.

> **Note on the dataset**: the dataset is **not** included in this repo (it was provided separately via Google Drive).
> Place your data under `data/` as described below.

---

## What you get

- ✅ Reproducible setup instructions for VIPE and Nerfstudio (WSL/Linux)
- ✅ Final exported model in model.ply file
- ✅ Scripts to convert photos → MP4, run VIPE, convert to COLMAP, train splatfacto, render a camera path, and export the splat

---

## Hardware / OS requirements

- Linux **or** Windows + **WSL2**
- NVIDIA GPU (recommended), CUDA-capable driver
- Enough VRAM for training (depends on dataset size; 8–16 GB+ recommended)

If using **WSL2** on Windows:
- Install WSL: `wsl --install`
- Install the **Windows** NVIDIA driver that supports WSL CUDA
- Consider increasing WSL memory/swap (see Troubleshooting)

---

## Repository structure

```
.
├── README.md
├── data/                          # (ignored) put your dataset here
├── scripts/
│   ├── 01_setup_vipe.sh
│   ├── 02_images_to_video.ps1
│   ├── 02_images_to_video.sh
│   ├── 03_run_vipe.sh
│   ├── 04_vipe_to_colmap.sh
│   ├── 05_setup_nerfstudio.sh
│   ├── 06_fix_ittnotify.sh
│   ├── 07_train_splatfacto.sh
│   ├── 08_render_camera_path.sh
│   └── 09_export_gaussian_splat.sh
└── .gitignore
```

---

## 0) Prerequisites

Install system packages (Ubuntu/WSL):

```bash
sudo apt-get update
sudo apt-get install -y git ffmpeg build-essential cmake ninja-build pkg-config
```

Verify GPU is visible:

```bash
nvidia-smi
```

---

## 1) Clone VIPE

```bash
git clone https://github.com/nv-tlabs/vipe.git
cd vipe
```

If you want to keep this repo separate from the upstream VIPE repo, you can:
- keep VIPE as a git submodule, or
- clone VIPE beside this repo and point scripts to it via `--vipe-dir`.

The scripts here assume you run them **inside the VIPE repo**.

---

## 2) Install VIPE (conda env)

From the VIPE repo root:

```bash
bash scripts/01_setup_vipe.sh
conda activate vipe
```

This performs:
- Miniconda install (if missing)
- `conda env create -f envs/base.yml`
- `pip install -r envs/requirements.txt --extra-index-url https://download.pytorch.org/whl/cu128`
- `pip install --no-build-isolation -e .`

> ⚠️ WSL note: `pip install -e .` can be memory-hungry. If it fails, see Troubleshooting.

---

## 3) Prepare the dataset (photos → 1 FPS MP4)

VIPE expects a video input. If you have 1 FPS photos (e.g. `dji_*_v.jpg`), convert them to MP4.

### Option A — PowerShell (Windows host)
From a folder containing images:

```powershell
.\scripts\02_images_to_video.ps1 -Pattern "dji_*_v.jpg" -OutMp4 "scene_small.mp4" -Preset small
```

Presets:
- `small`: scales to ~1600px width (faster training)
- `pad2000x1500`: pads/letterboxes to 2000×1500 (more detail)
- `none`: no scaling

### Option B — Bash (Linux/WSL)
```bash
bash scripts/02_images_to_video.sh --pattern "dji_*_v.jpg" --out scene_small.mp4 --preset small
```

Place the resulting MP4 in a convenient location. For example:
- `data/scene_small.mp4` (recommended)

---

## 4) Run VIPE inference

### Quick run
```bash
conda activate vipe
vipe infer data/scene_small.mp4
```

### Higher-quality (save SLAM map)
```bash
conda activate vipe
python run.py \
  pipeline=default \
  streams=raw_mp4_stream \
  streams.base_path=data/scene_small.mp4 \
  pipeline.output.save_slam_map=true
```

Outputs are written to:
- `vipe_results/` (default)

Visualize:
```bash
vipe visualize vipe_results/
```

---

## 5) Convert VIPE results → COLMAP format

```bash
conda activate vipe
bash scripts/04_vipe_to_colmap.sh --vipe-results vipe_results --use-slam-map
```

This creates:
- `vipe_results_colmap/<scene_name>/`

For Nerfstudio format you need to change folder structire a bit:
  ```colmap/sparse/0
                  -> cameras.txt, images.txt, points3D.txt
  images/images/frame_*.jpg```
---

## 6) Install Nerfstudio (separate env)

```bash
bash scripts/05_setup_nerfstudio.sh
conda activate nerfstudio
```

If you hit a `libittnotify` / `libtorch_cpu.so` symbol error on import or training:
```bash
bash scripts/06_fix_ittnotify.sh
# then re-open your shell or re-activate env:
conda deactivate && conda activate nerfstudio
```

Optional (if you need CUDA toolkit inside conda):
```bash
conda install -y -c nvidia cuda-toolkit=12.1
```
Optional (if you have gcc or arch isuues), one time fix to make it build:
```bash
  export CC=/usr/bin/gcc-12
  export CXX=/usr/bin/g++-12
  export CUDAHOSTCXX=/usr/bin/g++-12

  # also keep your GPU arch pinned
  export TORCH_CUDA_ARCH_LIST="8.6"

  # clean the failed CUDA extension build
  rm -rf ~/.cache/torch_extensions/*gsplat*
```

---

## 7) Train Gaussian Splatting (splatfacto)

Example:
```bash
conda activate nerfstudio
bash scripts/07_train_splatfacto.sh \
  --data vipe_results_colmap/scene_small \
  --downscale 2
```

This produces an output folder like:
- `outputs/scene_small/splatfacto/<timestamp>/config.yml`

---

## 8) Render a short trajectory video

You can create a path in Nerfstudio UI and save it.

### Render a saved camera path JSON (recommended)
```bash
conda activate nerfstudio
bash scripts/08_render_camera_path.sh \
  --load-config outputs/scene_small/splatfacto/<timestamp>/config.yml \
  --camera-path vipe_results_colmap/scene_small/camera_paths/<path>.json \
  --out renders/scene_small_demo.mp4
```

### Or render a spiral path
```bash
ns-render spiral \
  --load-config outputs/scene_small/splatfacto/<timestamp>/config.yml \
  --output-path renders/scene_small_spiral.mp4
```

---

## 9) Export Gaussian Splatting result

```bash
conda activate nerfstudio
bash scripts/09_export_gaussian_splat.sh \
  --load-config outputs/scene_small/splatfacto/<timestamp>/config.yml \
  --out-dir exports/splat
```

---

## Troubleshooting

### WSL: increase memory / swap
Create or edit `%UserProfile%\.wslconfig` on Windows:

```ini
[wsl2]
memory=16GB
processors=8
swap=16GB
```

Then restart WSL:
```powershell
wsl --shutdown
```

### Nerfstudio: CUDA extension build fails / wrong GCC
If `gsplat` CUDA extension build fails, try pinning GCC and GPU arch:

```bash
export CC=/usr/bin/gcc-12
export CXX=/usr/bin/g++-12
export CUDAHOSTCXX=/usr/bin/g++-12
export TORCH_CUDA_ARCH_LIST="8.6"   # example for RTX 30xx; adjust for your GPU
rm -rf ~/.cache/torch_extensions/*gsplat*
```

### VIPE inference rotates/flips unexpectedly
If the camera orientation looks wrong, try VIPE's alternate pipelines (e.g. wide-angle) and verify:
- your camera intrinsics,
- image order (correctly sorted),
- no missing frames / duplicates.

---

## License / attribution
- VIPE is by NVIDIA (nv-tlabs). Please follow VIPE’s original license.
- Nerfstudio is by the Nerfstudio team. Please follow Nerfstudio’s license.

