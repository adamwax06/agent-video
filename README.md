# agent-video

Edit video by talking to a coding agent. No timeline, no editing software.

The trick: every clip you bring in gets **transcribed with word-level
timestamps**. Finding a moment is a text search, and cutting it is arithmetic
— things an agent is great at. You describe the video you want; the agent
greps the transcripts, picks the cuts, and assembles the result with ffmpeg.

## What you need

- [Claude Code](https://claude.com/claude-code) (or any coding agent)
- `ffmpeg`, `node`, and [`uv`](https://docs.astral.sh/uv/) installed
  (`brew install ffmpeg node uv` on a Mac)

## How to use it

1. Drop a video file in a folder under `footage/`, e.g.
   `footage/my-interview/`.
2. Tell the agent: *"ingest footage/my-interview/"*. It runs
   `scripts/ingest.sh`, which transcribes the clip and makes a lightweight
   editing proxy.
3. Ask for what you want: *"make a 60-second cut of the best moments about
   pricing, with captions"*. The agent searches the transcripts, cuts, and
   renders into `projects/<video-name>/renders/`.
4. Watch the result, give notes in plain English, repeat.

## Layout

```
footage/    one folder per source clip: transcript + proxy live here
projects/   one folder per video you're making; final render in renders/
scripts/    ingest.sh — transcribe + proxy a raw clip
```

Raw video files are never committed to git (they're huge); transcripts and
final renders are. See `AGENTS.md` for the rules the agent follows.
