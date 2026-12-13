# Hush launch video

A launch video for Hush, about 50 seconds, 1920×1080 at 30 fps, built with
[HyperFrames](https://github.com/heygen-com/hyperframes). Everything renders on
your own Mac. The rendered files are not committed.

```
npm run render          # setup, then both cuts, with and without music -> renders/
```

| File | What it is |
| --- | --- |
| `renders/hush-launch.mp4` | Full cut |
| `renders/hush-launch-nocli.mp4` | Without the terminal beat: only what release 1.4.0 ships |
| `renders/*-nomusic.mp4` | The same pictures with only Hush's own sound |

Needs macOS with the Xcode command line tools, Node 22 or later, and ffmpeg at
`/opt/homebrew/bin/ffmpeg` (or set `FFMPEG`). The first run installs the pinned
npm packages here and HyperFrames downloads its own headless Chrome into
`.cache/`.

## Changing it

| To change | Edit |
| --- | --- |
| Scene order and length, music, loudness, terminal timing | `timeline.json` |
| Words on screen and how they move | `compositions/<scene>.html` |
| Colours, type | `assets/style.css` |
| Real app footage | `scripts/vm/` and then `npm run capture` |

Then `npm run setup` (rebuilds `index.html` and the soundtracks), `npm run
check`, and `npm run preview` to scrub through it. `index.html` is written by
`scripts/build.mjs`, so don't edit it by hand; `node scripts/build.mjs nocli`
switches it to the cut without the terminal beat.

The soundtrack is Hush's own noise generator, driven by what is on screen: the
slider positions are read from the recorded take (`scripts/track_panel.mjs`), so
the sound darkens and brightens exactly when the knob moves.

## Re-capturing the app

`npm run capture` needs [Tart](https://tart.run) and the image
`ghcr.io/cirruslabs/macos-golden-gate-base:latest`. It builds Hush from this
repository, runs it in a temporary VM, records the menu bar, the controls panel
and the `hush` command in Terminal, and deletes the VM. Nothing is launched or
recorded on the host.

Assets and their licences: [LICENSES.md](LICENSES.md). Shot list and script:
[STORYBOARD.md](STORYBOARD.md).
