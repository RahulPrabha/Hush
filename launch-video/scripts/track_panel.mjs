// Reads the recorded take of the controls panel and writes, per video frame,
// what the app was showing: panel open, noise type, cutoff, volume and the
// panel's bottom edge. The soundtrack and the panel's mask follow these values,
// so both stay in step with the picture after a re-capture.
//
// Usage: node scripts/track_panel.mjs
import { spawn } from "node:child_process";
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const W = 772, H = 1166, FPS = 30;
const ffmpeg = process.env.FFMPEG || "ffmpeg";

// All positions are pixels in the 2x recording of the 386x583 pt panel window.
const SPEECH_DOT = { x: 81, y: 295 };
const CUTOFF = { y: 497, from: 113, to: 645 };       // knob travel, x
const VOLUME = { brown: 692, speech: 498, from: 108, to: 646 };

const frames = [];
let pending = Buffer.alloc(0);
const proc = spawn(ffmpeg, ["-loglevel", "error", "-i", join(root, "assets/captures/panel.mp4"),
  "-f", "rawvideo", "-pix_fmt", "gray", "-"], { stdio: ["ignore", "pipe", "inherit"] });

const knob = (f, y, from, to) => {
  let sum = 0, n = 0;
  for (let x = from - 16; x <= to + 16; x++) if (f[y * W + x] > 200) { sum += x; n++; }
  return n ? Math.min(1, Math.max(0, (sum / n - from) / (to - from))) : null;
};

proc.stdout.on("data", (chunk) => {
  pending = Buffer.concat([pending, chunk]);
  while (pending.length >= W * H) {
    const f = pending.subarray(0, W * H);
    pending = pending.subarray(W * H);
    const open = f[100 * W + 40] < 20 && f[600 * W + 40] < 20;
    const speech = open && f[SPEECH_DOT.y * W + SPEECH_DOT.x] > 200;
    let bottom = 0;
    if (open) for (let y = 200; y < H && f[y * W + 40] < 20; y++) bottom = y;
    const cutoff = open && !speech ? knob(f, CUTOFF.y, CUTOFF.from, CUTOFF.to) : null;
    const volume = open ? knob(f, speech ? VOLUME.speech : VOLUME.brown, VOLUME.from, VOLUME.to) : null;
    frames.push({
      t: +(frames.length / FPS).toFixed(4), open, sound: speech ? "Speech Blocker" : "Brown",
      cutoff: cutoff === null ? null : Math.round(20 + cutoff * 480),
      volume: volume === null ? null : +volume.toFixed(3), bottom,
    });
  }
});
proc.on("close", (code) => {
  if (code !== 0 || !frames.some((f) => f.open)) {
    console.error("could not read the panel take");
    process.exit(1);
  }
  writeFileSync(join(root, "assets/generated/panel-track.json"), JSON.stringify(frames) + "\n");
  console.log(`tracked ${frames.length} frames`);
});
