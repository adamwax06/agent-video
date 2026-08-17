# First time here? Start with this.

You don't need to know how to code, and you never touch a timeline. You edit
video by having a conversation. Here's the whole loop:

## 1. One-time setup (10 minutes)

1. Install [Claude Code](https://claude.com/claude-code) — that's the agent
   you'll be talking to.
2. Install the tools it uses. On a Mac, open Terminal and paste:
   ```bash
   brew install ffmpeg node uv
   npx hyperframes skills update
   ```
   (The second line teaches the agent how to build titles and graphics.)
3. Open this folder in Claude Code.

## 2. Add a clip

Drag your video file (from your phone, a Zoom recording, whatever) into a new
folder inside `footage/` — for example `footage/dave-interview/`. Then tell
the agent:

> ingest footage/dave-interview

It transcribes every word with timestamps. That's what makes everything else
work: the agent can now *search* your footage like text instead of watching it.

**Check the transcript.** Open `footage/dave-interview/transcript.md` and
skim for misheard names or product terms — tell the agent to fix any you find.

## 3. Describe the video you want

Just say it in plain English:

> Make a 45-second cut of Dave's best moments about onboarding. Add captions
> and open with a title card that says "Dave — Head of Ops".

The agent finds the quotes in the transcript, cuts the clip, builds the
graphics, and renders a video into `projects/<name>/renders/`.

## 4. Watch it and give notes

Open the render, then talk to the agent like you'd talk to an editor:

> The second quote drags — trim it. Make the captions bigger. Can the title
> card use our blue?

Repeat until you like it. That's the whole job.

## Setting up your branding (once, in plain English)

Tell the agent what your brand looks like and ask it to remember:

> Set up our branding: logo is attached, our colors are dark green #1B3B2F
> and cream #F5F0E6, headlines in a bold serif, and we always sign off with
> "Made by Arctic". Save this so every video uses it.

The agent writes it into a `brand/` folder (colors, fonts, logo files, do's
and don'ts) and reads it before styling any video. To change it later, just
say so: "our accent color is now orange" — it updates `brand/` and future
videos follow.

Same idea for reusable pieces. When you like something in a video:

> Save that lower-third as a reusable component called "name-tag" so we can
> use it in every interview.

It lands in `components/`, and next time you can just say "add the name-tag
for Sarah".
