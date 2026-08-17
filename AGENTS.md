# AGENTS.md

## What this repo is

A video-editing workspace driven by a coding agent. Raw footage is transcribed
at ingest with word-level timings, so finding a quote is
`grep footage/*/transcript.md` and cutting it is arithmetic, not scrubbing.

- `footage/<clip-slug>/` — one folder per source clip: `transcript.md`
  (grep target), `transcript.json` (word-exact timings), `probe.txt`
  (stream info), `proxy.mp4` (1080p editing proxy, gitignored).
- `projects/<video-name>/` — one folder per video being made. Final render
  goes in `renders/<video-name>.mp4`.
- `scripts/ingest.sh` — transcribe + proxy a raw clip.
- `brand/` (once the user sets one up) — colors, fonts, logos, rules. Read it
  before styling anything; when the user describes their brand in
  conversation, persist it here.
- `components/` — reusable composition snippets. When the user asks to save
  an element for reuse, put it here and use it by name thereafter.

## Workflow

1. **Ingest**: `bash scripts/ingest.sh footage/<clip-slug>/ [raw-file]`.
   Then skim `transcript.md` for obvious mishears (names, product terms —
   Whisper gets these confidently wrong) and fix them in both transcript
   files. Add tricky names to `footage/<clip-slug>/vocab.txt` before
   ingesting if you know them up front.
2. **Find moments**: `grep -ri "phrase" footage/*/transcript.md`, then get
   word-exact in/out times from that clip's `transcript.json`.
3. **Cut**: edit against `proxy.mp4`; render the final from the original raw
   file. Use ffmpeg; re-encode at cut points (stream-copy cuts land on
   keyframes and drift).
4. **Compose**: anything designed — titles, captions, overlays, motion
   graphics, or the whole video — is a HyperFrames composition (HTML →
   rendered MP4). Route through the `/hyperframes` skill; if it isn't
   installed, run `npx hyperframes skills update` first. Plain ffmpeg concat
   is fine only for graphics-free assembly.
5. **Ship**: render to `projects/<video-name>/renders/<video-name>.mp4` and
   ask the human to review it before calling it done.

## Cutting tips

- Cut on sentence boundaries from `transcript.json`; pad ~150ms before the
  first word and ~250ms after the last so speech doesn't clip.
- Captions, if asked for, are verbatim from the transcript with word timings.
- Loudness-normalize the final: `-af loudnorm=I=-16:TP=-1.5:LRA=11`.

## Git policy — finals only

Commit: scripts, transcripts, probe text, project files, and the one final
render per project. Never commit: raw footage, proxies, section cuts,
snapshots, or intermediate renders. Keep a `projects/<name>/cuts.sh` that can
regenerate intermediates from `footage/`, so the repo stays reproducible.
