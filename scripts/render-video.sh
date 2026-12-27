#!/usr/bin/env bash
set -euo pipefail
AUDIO="${1:-assets/audio/track.mp3}"
OUTPUT="${2:-output/athar-studio.mp4}"
LOGO="assets/brand/logo.png"
mkdir -p "$(dirname "$OUTPUT")" tmp
if [[ ! -f "$AUDIO" ]]; then echo "Audio file not found: $AUDIO" >&2; exit 2; fi
if [[ ! -f "$LOGO" ]]; then echo "Official logo not found: $LOGO" >&2; exit 2; fi
for cmd in ffmpeg ffprobe; do command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 3; }; done
DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$AUDIO")"
if [[ -z "$DURATION" ]]; then echo "Could not read audio duration." >&2; exit 4; fi
# Use the uploaded official PNG directly; fit it inside the vertical video without cropping.
ffmpeg -y -hide_banner -loglevel warning \
  -f lavfi -i "color=c=071a3a:s=1080x1920:r=30:d=$DURATION" \
  -loop 1 -framerate 30 -i "$LOGO" -i "$AUDIO" \
  -filter_complex "[0:v]drawbox=x=0:y=0:w=iw:h=ih:color=0b2b58@0.24:t=fill[v0];[1:v]scale=980:980:force_original_aspect_ratio=decrease[logo];[v0][logo]overlay=(W-w)/2:(H-h)/2,fade=t=in:st=0:d=2,format=yuv420p[v]" \
  -map "[v]" -map 2:a:0 -c:v libx264 -preset medium -crf 20 -r 30 \
  -c:a aac -b:a 192k -pix_fmt yuv420p -shortest -movflags +faststart "$OUTPUT"
echo "Created: $OUTPUT"
