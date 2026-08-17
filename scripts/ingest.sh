#!/usr/bin/env bash
# ingest.sh — bring a raw clip into the repo.
#
#   bash scripts/ingest.sh footage/<clip-slug>/ [path/to/raw.(mov|mp4)]
#
# Produces in the clip dir:
#   transcript.json   word-level timings (WhisperX + wav2vec2 alignment)
#   transcript.md     timestamped readable transcript (committed; grep target)
#   probe.txt         ffprobe stream/format summary (committed)
#   proxy.mp4         1080p SDR BT.709 editing proxy (gitignored)
# The raw file stays where it is — never committed.
#
# Model: WHISPER_MODEL=small default; use medium for tough audio.
# Optional: footage/<clip-slug>/vocab.txt — one domain term per line, fed to
# Whisper as a hint so it spells names/products right.
set -euo pipefail
cd "$(dirname "$0")/.."

CLIP="${1:?usage: ingest.sh footage/<clip-slug>/ [raw-file]}"
mkdir -p "$CLIP"
RAW="${2:-}"
if [[ -z "$RAW" ]]; then
  RAW=$(find "$CLIP" -maxdepth 1 \( -name "*.mov" -o -name "*.mp4" \) ! -name proxy.mp4 | head -1)
fi
[[ -f "$RAW" ]] || { echo "no raw clip found (pass a path)" >&2; exit 1; }
MODEL="${WHISPER_MODEL:-small}"

echo "[ingest] probe"
ffprobe -v error -show_entries format=duration,size \
  -show_entries stream=codec_type,codec_name,width,height,pix_fmt,color_transfer,r_frame_rate \
  "$RAW" > "$CLIP/probe.txt"

echo "[ingest] transcribe (whisperx $MODEL)"
PROMPT_ARGS=()
if [[ -f "$CLIP/vocab.txt" ]]; then
  VOCAB=$(grep -v '^#' "$CLIP/vocab.txt" | paste -sd ', ' -)
  PROMPT_ARGS=(--initial_prompt "Vocabulary: ${VOCAB}.")
fi
AUDIO=$(mktemp /tmp/ingest-XXXX.wav)
ffmpeg -y -v error -i "$RAW" -map 0:a:0 -vn -ac 1 -ar 16000 "$AUDIO"
WXDIR=$(mktemp -d /tmp/ingest-wx-XXXX)
# torch has no cp314 wheels — pin python 3.12
uvx --python 3.12 whisperx==3.8.6 "$AUDIO" --model "$MODEL" --language en \
  --output_dir "$WXDIR" --output_format json --device cpu --compute_type int8 \
  "${PROMPT_ARGS[@]}" >/dev/null 2>&1 || \
uvx --python 3.12 whisperx==3.8.6 "$AUDIO" --model "$MODEL" --language en \
  --output_dir "$WXDIR" --output_format json --device cpu --compute_type int8 >/dev/null

node - "$WXDIR"/*.json "$CLIP" <<'EOF'
const fs = require("fs");
const [wx, clip] = process.argv.slice(2);
const d = JSON.parse(fs.readFileSync(wx, "utf8"));
const words = d.segments.flatMap((s) => s.words || []).filter((w) => "start" in w)
  .map((w) => ({ text: (w.word || w.text || "").trim(), start: w.start, end: w.end, type: "word" }));
const text = words.map((w) => w.text).join(" ");
fs.writeFileSync(`${clip}/transcript.json`, JSON.stringify({ text, language_code: d.language || "en", words }, null, 1));
// timestamped paragraphs on >2s gaps
const paras = [];
let cur = null;
for (const w of words) {
  if (!cur || w.start - cur.end > 2) { if (cur) paras.push(cur); cur = { start: w.start, end: w.end, text: w.text }; }
  else { cur.text += " " + w.text; cur.end = w.end; }
}
if (cur) paras.push(cur);
const ts = (t) => `${String(Math.floor(t / 3600)).padStart(2, "0")}:${String(Math.floor((t % 3600) / 60)).padStart(2, "0")}:${String(Math.floor(t % 60)).padStart(2, "0")}`;
fs.writeFileSync(`${clip}/transcript.md`,
  `# Transcript\n\nWord-exact timings: transcript.json.\n\n` +
  paras.map((p) => `**[${ts(p.start)}]** ${p.text}`).join("\n\n") + "\n");
console.log(`[ingest] ${words.length} words, ${paras.length} paragraphs`);
EOF

echo "[ingest] proxy (1080p SDR; HLG/HDR tone-mapped)"
# brew ffmpeg lacks libzimg — static build via uvx
if ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 "$RAW" | grep -q "arib-std-b67\|smpte2084"; then
  TM="zscale=t=linear:npl=100,tonemap=hable:desat=0,zscale=p=bt709:t=bt709:m=bt709:r=tv,format=yuv420p,"
else
  TM=""
fi
uvx --from static-ffmpeg static_ffmpeg -y -v error -i "$RAW" \
  -vf "${TM}scale=1920:-2" -map 0:v:0 -map 0:a:0 \
  -c:v libx264 -crf 20 -preset fast -pix_fmt yuv420p -c:a aac -b:a 160k \
  -movflags +faststart "$CLIP/proxy.mp4"

rm -f "$AUDIO"; rm -rf "$WXDIR"
echo "[ingest] ✅ $CLIP — now review transcript.md for mishears (names, product terms)"
