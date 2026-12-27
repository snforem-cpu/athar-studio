#!/usr/bin/env bash
set -euo pipefail
AUDIO="${1:-assets/audio/track.mp3}"
OUTPUT="${2:-output/athar-studio.mp4}"
LOGO="assets/brand/logo.svg"
mkdir -p "$(dirname "$OUTPUT")" tmp
if [[ ! -f "$AUDIO" ]]; then echo "Audio file not found: $AUDIO" >&2; exit 2; fi
for cmd in ffmpeg ffprobe convert; do command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 3; }; done
DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$AUDIO")"
if [[ -z "$DURATION" ]]; then echo "Could not read audio duration." >&2; exit 4; fi
convert -background none "$LOGO" -resize 900x900 tmp/athar-logo.png
# A calm midnight-blue canvas with a subtle gold halo; the logo remains crisp.
ffmpeg -y -hide_banner -loglevel warning \
  -f lavfi -i "color=c=#0b1529:s=1080x1920:r=30:d=$DURATION" \
  -loop 1 -framerate 30 -i tmp/athar-logo.png -i "$AUDIO" \
  -filter_complex "[0:v]format=rgba,drawbox=x=0:y=0:w=iw:h=ih:color=#142744@0.35:t=fill[v0];[v0][1:v]overlay=(W-w)/2:(H-h)/2-80,fade=t=in:st=0:d=2,format=yuv420p[v]" \
  -map "[v]" -map 2:a:0 -c:v libx264 -preset medium -crf 20 -r 30 \
  -c:a aac -b:a 192k -pix_fmt yuv420p -shortest -movflags +faststart "$OUTPUT"
echo "Created: $OUTPUT"
