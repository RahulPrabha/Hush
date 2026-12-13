# Storyboard and script

**One line:** Hush is brown noise that lives in your menu bar: one right-click,
nothing to sign into, nothing leaving your Mac.

**Shape:** the desktop is the world. The video opens on the real menu bar, the
icon is clicked, and the same panel carries from shot to shot. There is no
voice-over; the words are on screen and the sound is the app's own.

Two other shapes were considered: a "noisy office" cold open that the app then
silences (needs sound effects and footage Hush has nothing to do with), and a
sound-first piece with only a waveform (hides the product). This one shows the
real app from the first frame.

## Shots (full cut, 50.2 s)

| # | Time (s) | On screen | Text | Sound |
| --- | --- | --- | --- | --- |
| 1 | 0.0–5.0 | Close on the menu bar. The pointer right-clicks the Hush icon and it changes from stopped to playing | "Brown noise, one right-click away." then "No window to open. Right-click to stop, too." | Silence, then brown noise starts on the click |
| 2 | 5.0–8.6 | Three lines, one at a time | "No browser tab." "No streaming." "No account." | Brown noise, music in |
| 3 | 8.6–12.1 | App icon and name; the icon flies up into the menu bar | "Hush" / "Ambient noise in your menu bar" | Brown noise |
| 4 | 12.1–25.2 | One recorded take: left-click, cutoff down and up, Speech Blocker, volume down. The camera moves in on each slider | "Left-click for controls." "Darker, or brighter. Low-pass cutoff, 20 to 500 Hz" "Tune out the voices. Speech Blocker masks nearby talk" "Set it, and it stays. Hush remembers sound and volume" | The sound follows the knobs |
| 5 | 25.2–32.0 | The same panel turns light, runs through French, German, Japanese, Korean, Chinese, Portuguese and Italian, then has Launch at login on | "Light or dark." "Nine languages." "Launch at login. Off until you turn it on" | Brown noise |
| 6 | 32.0–40.4 | A real Terminal window running `hush play speech-blocker`, `hush volume 40`, `hush status` | "Or just ask your terminal." with "Coming in the next release" | Silence until the first command starts the sound |
| 7 | 40.4–44.8 | Type only | "Offline. Private." "Every sound is generated live on your Mac." "No analytics. No audio files." | Music rises |
| 8 | 44.8–50.2 | App icon, name, address | "Hush" "Brown noise in your menu bar" "Pay what you want · macOS 13 or later" "github.com/RahulPrabha/Hush" | Music and noise fade out |

The cut without the terminal beat drops shot 6 and runs 41.8 s.

## Voice-over, if wanted

The cut is made to work without one. A script that fits the timings:

> Need some quiet? Right-click. That's brown noise. No tab, no stream, no
> account. This is Hush, in your Mac's menu bar. Left-click to shape it: darker,
> or brighter. People talking? Switch to Speech Blocker. Set it once and it
> remembers. Light or dark, nine languages, and it can start when you log in.
> Soon, you can drive it from your terminal. It works completely offline; every
> sound is made live on your Mac. Hush. Pay what you want.

Voice: the author's own (free), or a synthetic Kokoro voice run locally through
`hyperframes tts` (free, Apache-2.0).

## What each claim rests on

| Claim | Where |
| --- | --- |
| Right-click starts and stops; left-click opens controls | README, `HushApp.swift`, shown live in shots 1 and 4 |
| Brown noise and Speech Blocker; cutoff 20 to 500 Hz | README, `AudioEngine.swift`, `ContentView.swift` |
| Remembers sound and volume | README "How it works" / saved settings |
| Light or dark, nine languages, launch at login off by default | Release 1.4.0 notes; captured in the app |
| `hush` command line tool | On `main` (pull request #13), **not in release 1.4.0** |
| Offline, no account, no analytics, no audio files, generated live | README and App Store description |
| Pay what you want, macOS 13 or later | README |

Not claimed: the iPhone app (in the source, not announced here), focus or health
benefits, "free", App Store availability.

## Shorter and vertical versions

- **20 s cut:** shots 1, 3, the Speech Blocker half of 4, and 8. In
  `timeline.json` drop the other scenes; trim the panel take with a media offset
  in `scripts/build.mjs`. About an hour.
- **Vertical 1080×1920:** the captures are 2× so there is resolution to spare.
  Each scene needs a second layout (words above, panel or menu bar below), the
  camera positions in `hook.html` and `panel.html` re-aimed, and a narrower
  Terminal window re-captured (56 columns is too small on a phone). About half a
  day, most of it the terminal and panel framing.
