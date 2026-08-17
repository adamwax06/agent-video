# footage/ — source clips and their transcripts

One folder per clip: `footage/<clip-slug>/`. **Raw video never goes in git**
(see `.gitignore`); each clip commits its text artifacts:

- `transcript.json` — word-level timings (the machine-readable index)
- `transcript.md` — timestamped readable transcript (**grep this to find quotes**)
- `probe.txt` — stream/format info
- `vocab.txt` — optional: names and terms Whisper should spell right

Ingest a new clip:

```bash
bash scripts/ingest.sh footage/<clip-slug>/ [path/to/raw.mov]
```

Find a moment:

```bash
grep -ri "the phrase you remember" footage/*/transcript.md
```
