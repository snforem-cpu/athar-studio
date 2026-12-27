#!/usr/bin/env bash
set -euo pipefail

AUDIO="${1:-assets/audio/track.mp3}"
OUTDIR="${2:-output}"
LYRICS="${3:-assets/lyrics/track.srt}"
LOGO="assets/brand/logo.png"
BG_DIR="assets/backgrounds"

mkdir -p "$OUTDIR" tmp
for f in "$AUDIO" "$LOGO" "$BG_DIR/01-dawn.svg" "$BG_DIR/02-night.svg" "$BG_DIR/03-path.svg" "$BG_DIR/04-water.svg"; do
  [[ -f "$f" ]] || { echo "Required file not found: $f" >&2; exit 2; }
done
for cmd in ffmpeg ffprobe rsvg-convert python3; do
  command -v "$cmd" >/dev/null || { echo "Missing dependency: $cmd" >&2; exit 3; }
done

DURATION="$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$AUDIO")"
[[ -n "$DURATION" ]] || { echo "Could not read audio duration." >&2; exit 4; }

for n in 01-dawn 02-night 03-path 04-water; do
  rsvg-convert -w 1920 -h 1080 "$BG_DIR/$n.svg" -o "tmp/$n.png"
done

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
Style: Main,Noto Naskh Arabic,$fontsize,&H00F7EEDB,&H000000FF,&H90101625,&H90000000,0,0,0,0,100,100,1.4,0,1,2.5,1.5,2,100,100,$margin,1
Style: Gold,Noto Naskh Arabic,$fontsize,&H003FC9E8,&H000000FF,&H90101625,&H90000000,1,0,0,0,100,100,2,0,1,2.5,1.5,2,100,100,$margin,1
Style: Small,Noto Naskh Arabic,$((fontsize*65/100)),&H00D8D0C2,&H000000FF,&H90101625,&H90000000,0,0,0,0,100,100,1,0,1,2,1,2,100,100,$margin,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
Dialogue: 1,0:00:00.40,0:00:04.00,Gold,,0,0,0,,أَثَر ستوديو يقدم
Dialogue: 1,0:00:04.00,0:00:08.00,Gold,,0,0,0,,يا رب إني إليك رجعت
Dialogue: 0,0:00:08.00,0:00:10.00,Small,,0,0,0,,كلمات
Dialogue: 1,0:00:10.00,0:00:11.80,Main,,0,0,0,,يامن الكيلاني
Dialogue: 0,0:00:11.80,0:00:13.30,Small,,0,0,0,,ألحان
Dialogue: 1,0:00:13.30,0:00:15.10,Main,,0,0,0,,آسر النور
Dialogue: 0,0:00:15.10,0:00:16.60,Small,,0,0,0,,أداء وغناء
Dialogue: 1,0:00:16.60,0:00:18.40,Main,,0,0,0,,سراج الدين
Dialogue: 0,0:00:18.40,0:00:19.90,Small,,0,0,0,,توزيع موسيقي
Dialogue: 1,0:00:19.90,0:00:21.70,Main,,0,0,0,,سليم الوتري
Dialogue: 0,0:00:21.70,0:00:23.20,Small,,0,0,0,,إنتاج موسيقي
Dialogue: 1,0:00:23.20,0:00:25.00,Main,,0,0,0,,مازن الأثير
Dialogue: 0,0:00:25.00,0:00:26.50,Small,,0,0,0,,إخراج فني
Dialogue: 1,0:00:26.50,0:00:28.50,Main,,0,0,0,,ليث الكنان
EOF
  python3 - "$path" "$DURATION" <<'PY'
import sys
p, duration = sys.argv[1], float(sys.argv[2])
def ts(t):
    h=int(t//3600); m=int((t%3600)//60); s=t%60
    return f"{h}:{m:02d}:{s:05.2f}"
start=max(0.0,duration-7.0)
with open(p,"a",encoding="utf-8") as f:
    f.write(f"Dialogue: 1,{ts(start)},{ts(duration)},Gold,,0,0,0,,أَثَر ستوديو\\Nأغانٍ تلامس القلب وتترك أثراً\n")
PY
}

render() {
  local tag="$1" width="$2" height="$3" font="$4" margin="$5"
  local seg
  seg="$(python3 - "$DURATION" <<'PY'
import sys
print(f"{(float(sys.argv[1])+3*1.2)/4:.5f}")
PY
)"
  local ass="tmp/credits-$tag.ass"
  local output="$OUTDIR/athar-studio-$tag.mp4"
  make_ass "$ass" "$width" "$height" "$font" "$margin"

  local scale_logo=$((height*42/100))
  if [[ "$tag" == "youtube" ]]; then scale_logo=430; fi

  local filters=""
  for i in 0 1 2 3; do
    local bg
    case "$i" in
      0) bg="01-dawn" ;;
      1) bg="02-night" ;;
      2) bg="03-path" ;;
      3) bg="04-water" ;;
    esac
    filters+="[$i:v]scale=${width}:${height}:force_original_aspect_ratio=increase,crop=${width}:${height},zoompan=z='min(zoom+0.00022,1.12)':x='iw/2-(iw/zoom/2)+sin(on/180)*9':y='ih/2-(ih/zoom/2)':d=1:s=${width}x${height}:fps=30,trim=duration=$seg,setpts=PTS-STARTPTS[v$i];"
  done
  local offset1 offset2 offset3
  offset1="$(python3 -c "print(float('$seg')-1.2)")"
  offset2="$(python3 -c "print(2*float('$seg')-2.4)")"
  offset3="$(python3 -c "print(3*float('$seg')-3.6)")"
  filters+="[v0][v1]xfade=transition=fade:duration=1.2:offset=$offset1[x1];[x1][v2]xfade=transition=fade:duration=1.2:offset=$offset2[x2];[x2][v3]xfade=transition=fade:duration=1.2:offset=$offset3[scenes];"
  filters+="[scenes]drawbox=x='mod(t*125\\,W)-W*0.35':y=0:w='W*0.12':h=H:color=0xF5D9A0@0.035:t=fill,vignette=PI/5[atmosphere];"
  filters+="[4:v]scale=$scale_logo:$scale_logo:force_original_aspect_ratio=decrease,format=rgba,colorchannelmixer=aa=0.98[brand];"
  filters+="[atmosphere][brand]overlay=(W-w)/2:(H-h)*0.16:enable='between(t,0,7)+gte(t,$(python3 -c "print(max(0,float('$DURATION')-7))"))'[withlogo];"
  filters+="[withlogo]subtitles=$ass:fontsdir=/usr/share/fonts/truetype/noto,fade=t=in:st=0:d=1.4,fade=t=out:st=$(python3 -c "print(max(0,float('$DURATION')-1.6))"):d=1.6,format=yuv420p[v1]"

  local video_map="[v1]"
  if [[ -f "$LYRICS" ]]; then
    filters+=";[v1]subtitles=$LYRICS:fontsdir=/usr/share/fonts/truetype/noto[v]"
    video_map="[v]"
  fi

  ffmpeg -y -hide_banner -loglevel warning \
    -loop 1 -framerate 30 -t "$seg" -i tmp/01-dawn.png \
    -loop 1 -framerate 30 -t "$seg" -i tmp/02-night.png \
    -loop 1 -framerate 30 -t "$seg" -i tmp/03-path.png \
    -loop 1 -framerate 30 -t "$seg" -i tmp/04-water.png \
    -loop 1 -framerate 30 -i "$LOGO" -i "$AUDIO" \
    -filter_complex "$filters" \
    -map "$video_map" -map 5:a:0 -t "$DURATION" \
    -c:v libx264 -preset medium -crf 19 -r 30 -pix_fmt yuv420p \
    -c:a aac -b:a 256k -shortest -movflags +faststart "$output"
  echo "Created: $output"
}

render "youtube" 1920 1080 54 100
render "vertical" 1080 1920 64 150
