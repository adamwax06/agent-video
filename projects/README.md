# projects/ — one folder per video

Each video gets `projects/<video-name>/` with:

- `cuts.sh` — the ffmpeg commands that build the video from `footage/`
- `renders/<video-name>.mp4` — the final render (the only video file committed)

Intermediates (section cuts, drafts) live here while working but are
gitignored and deleted when the video ships.
