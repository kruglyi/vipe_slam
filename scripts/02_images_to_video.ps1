param(
    [Parameter(Mandatory=$false)]
    [string]$Pattern = "dji_*_v.jpg",

    [Parameter(Mandatory=$false)]
    [string]$OutMp4 = "scene.mp4",

    [Parameter(Mandatory=$false)]
    [ValidateSet("none","small","pad2000x1500")]
    [string]$Preset = "small",

    [Parameter(Mandatory=$false)]
    [int]$Fps = 1
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found in PATH. Install ffmpeg first."
}

$files = Get-ChildItem -File $Pattern | Sort-Object Name
if ($files.Count -eq 0) {
    throw "No files found for pattern: $Pattern"
}

# Create ffconcat list (ensures exact timing; last file has no duration line)
"ffconcat version 1.0" | Set-Content -Encoding ascii list.txt
for ($i=0; $i -lt $files.Count; $i++) {
    Add-Content -Encoding ascii list.txt ("file '{0}'" -f $files[$i].FullName)
    if ($i -lt $files.Count-1) { Add-Content -Encoding ascii list.txt "duration 1" }
}

# Build video filter by preset
$vf = ""
switch ($Preset) {
    "none" { $vf = "fps=$Fps" }
    "small" { $vf = "scale=1600:-2,fps=$Fps,scale=trunc(iw/2)*2:trunc(ih/2)*2" }
    "pad2000x1500" { $vf = "fps=$Fps,scale=2000:1500:force_original_aspect_ratio=decrease,pad=2000:1500:(ow-iw)/2:(oh-ih)/2" }
}

Write-Host "Creating $OutMp4 from $($files.Count) images @ ${Fps}fps (Preset=$Preset)..."

ffmpeg -hide_banner -y -safe 0 -i list.txt -vf $vf -c:v libx264 -pix_fmt yuv420p $OutMp4

Write-Host "✅ Done: $OutMp4"
