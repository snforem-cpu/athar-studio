#!/usr/bin/env bash
set -euo pipefail

AUDIO="${1:-assets/audio/track.mp3}"
OUTDIR="${2:-output}"
LOGO="assets/brand/logo.png"
LYRICS="${3:-assets/lyrics/track.srt}"

mkdir -p "$OUTDIR" tmp
for f in "$AUDIO" "$LOGO"; do
  [[ -f "$f" ]] || { echo "Required file not found: $f" >&2; exit 2; }
done
for cmd in ffmpeg ffprobe; do
  command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 3; }
done

DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$AUDIO")"
[[ -n "$DURATION" ]] || { echo "Could not read audio duration." >&2; exit 4; }

make_ass() {
  local path="$1" width="$2" height="$3" fontsize="$4" margin="$5"
  cat > "$path" <<EOF
[Script Info]
Title: Athar Studio — يا رب إني إليك رجعت
ScriptType: v4.00+
PlayResX: $width
PlayResY: $height
WrapStyle: 2
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Main,Noto Naskh Arabic,$fontsize,&H00F7EEDB,&H000000FF,&H80101625,&H90000000,0,0,0,0,100,100,1.2,0,1,2.4,1.2,2,80,80,$margin,1
Style: Gold,Noto Naskh Arabic,$fontsize,&H003FC9E8,&H000000FF,&H80101625,&H90000000,1,0,0,0,100,100,1.5,0,1,2.5,1.4,2,80,80,$margin,1
Style: Small,Noto Naskh Arabic,$((fontsize*62/100)),&H00D8D0C2,&H000000FF,&H80101625,&H90000000,0,0,0,0,100,100,1,0,1,2,1,2,80,80,$margin,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
Dialogue: 0,0:00:00.50,0:00:03.30,Small,,0,0,0,,يقدم
Dialogue: 1,0:00:03.30,0:00:06.20,Gold,,0,0,0,,أَثَر ستوديو
Dialogue: 0,0:00:06.20,0:00:09.00,Main,,0,0,0,,يا رب إني إليك رجعت
Dialogue: 0,0:00:09.00,0:00:10.80,Small,,0,0,0,,كلمات
Dialogue: 1,0:00:10.80,0:00:12.60,Main,,0,0,0,,يامن الكيلاني
Dialogue: 0,0:00:12.60,0:00:14.10,Small,,0,0,0,,ألحان
Dialogue: 1,0:00:14.10,0:00:15.60,Main,,0,0,0,,آسر النور
Dialogue: 0,0:00:15.60,0:00:17.10,Small,,0,0,0,,أداء وغناء
Dialogue: 1,0:00:17.10,0:00:18.70,Main,,0,0,0,,سراج الدين
Dialogue: 0,0:00:18.70,0:00:20.20,Small,,0,0,0,,توزيع موسيقي
Dialogue: 1,0:00:20.20,0:00:21.80,Main,,0,0,0,,سليم الوتري
Dialogue: 0,0:00:21.80,0:00:23.30,Small,,0,0,0,,إنتاج موسيقي
Dialogue: 1,0:00:23.30,0:00:24.90,Main,,0,0,0,,مازن الأثير
Dialogue: 0,0:00:24.90,0:00:26.40,Small,,0,0,0,,إخراج فني
Dialogue: 1,0:00:26.40,0:00:28.00,Main,,0,0,0,,ليث الكنان
Dialogue: 0,0,0:00:00.00,0:00:00.00,Small,,0,0,0,, 
EOF
  # The end card is positioned relative to the actual track duration.
  python3 - "$path" "$DURATION" <<'PY'
import sys
p, duration = sys.argv[1], float(sys.argv[2])
start = max(0.0, duration - 7.0)
end = duration
def ts(t):
    h=int(t//3600); m=int((t%3600)//60); s=t%60
    return f"{h}:{m:02d}:{s:05.2f}"
with open(p, "a", encoding="utf-8") as f:
    f.write(f"Dialogue: 1,{ts(start)},{ts(end)},Gold,,0,0,0,,أَثَر ستوديو\\Nأغانٍ تلامس القلب وتترك أثراً\n")
PY
}

render() {
  local tag="$1" width="$2" height="$3" font="$4" margin="$5"
  local ass="tmp/credits-$tag.ass"
  local output="$OUTDIR/athar-studio-$tag.mp4"
  make_ass "$ass" "$width" "$height" "$font" "$margin"

  local filters="[0:v]drawbox=x='W*0.08+sin(t*0.22)*W*0.04':y=0:w='W*0.30':h=H:color=0xC69A4A@0.045:t=fill,drawbox=x='W*0.62+cos(t*0.16)*W*0.05':y=0:w='W*0.22':h=H:color=0x4A78B8@0.035:t=fill,vignette=PI/5,noise=alls=2:allf=t+u,format=yuv420p[bg];[1:v]scale=$((width*62/100)):$((height*62/100)):force_original_aspect_ratio=decrease,format=rgba,fade=t=in:st=0:d=2:alpha=1[logo];[bg][logo]overlay=(W-w)/2:(H-h)*0.28:format=auto,fade=t=in:st=0:d=1.6,subtitles=$ass:fontsdir=/usr/share/fonts/truetype/noto[v1]"
  local video_map="[v1]"
  if [[ -f "$LYRICS" ]]; then
    filters="$filters;[v1]subtitles=$LYRICS:fontsdir=/usr/share/fonts/truetype/noto[v]"
    video_map="[v]"
  fi

  ffmpeg -y -hide_banner -loglevel warning \
    -f lavfi -i "color=c=071426:s=${width}x${height}:r=30:d=$DURATION" \
    -loop 1 -framerate 30 -i "$LOGO" -i "$AUDIO" \
    -filter_complex "$filters" \
    -map "$video_map" -map 2:a:0 -c:v libx264 -preset medium -crf 19 -r 30 \
    -c:a aac -b:a 256k -pix_fmt yuv420p -shortest -movflags +faststart "$output"
  echo "Created: $output"
}

render "youtube" 1920 1080 54 110
render "vertical" 1080 1920 68 180
