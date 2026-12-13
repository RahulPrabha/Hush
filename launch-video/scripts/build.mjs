// Writes a cut from timeline.json: index.html, the values the scenes read, the
// takes fitted to their scenes and the soundtracks. Timings inside the panel
// scene come from the recorded take itself.
//
// Usage: node scripts/build.mjs [full|nocli]   (scripts/setup.sh runs it)
import { execFileSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const at = (p) => join(root, p);
const read = (p) => JSON.parse(readFileSync(at(p), "utf8"));
const ffmpeg = process.env.FFMPEG || "ffmpeg";
const run = (args) => execFileSync(ffmpeg, ["-loglevel", "error", "-y", ...args]);
const r3 = (n) => +n.toFixed(3);

const timeline = read("timeline.json");
const track = read("assets/generated/panel-track.json");
const duration = Object.fromEntries(timeline.scenes.map((s) => [s.id, s.duration]));

// The scenes are laid out around where the panel and icon sat on the capture
// screen. If a new capture moves them, say so instead of rendering a skewed cut.
const geometry = read("assets/captures/geometry.json");
if (String(geometry.window) !== "1158,26" || String(geometry.icon) !== "1351,15") {
  throw new Error(`panel or icon moved (${JSON.stringify(geometry)}): update the positions in compositions/`);
}

// ---- what happens, and when, in the panel take --------------------------------
const first = (test, from = 0) => {
  const i = track.findIndex((f, n) => n >= from && test(f, n));
  if (i < 0) throw new Error("the panel take is missing an expected action: capture again");
  return i;
};
// Runs of frames in which a slider moves; pauses under 0.4 s belong to one drag.
const moves = (key, step, from, to) => {
  const runs = [];
  let last = null;
  for (let i = from; i < to; i++) {
    const v = track[i][key];
    if (v === null) continue;
    // Compare with the last value that counted, so an eased, slow start adds up.
    if (last === null) last = v;
    if (Math.abs(v - last) >= step) {
      const run = runs.at(-1);
      if (run && i - run[1] < 12) run[1] = i;
      else runs.push([i - 1, i]);
      last = v;
    }
  }
  return runs.filter(([a, b]) => b - a > 3);
};
const open = first((f) => f.open);
const speech = first((f) => f.sound === "Speech Blocker", open);
const drags = moves("cutoff", 3, open, speech);
const volumeDrags = moves("volume", 0.005, speech + 30, track.length);
if (drags.length !== 2 || volumeDrags.length !== 1) {
  throw new Error(`expected 2 cutoff drags and 1 volume drag, found ${drags.length} and ${volumeDrags.length}`);
}
const actions = readFileSync(at("assets/captures/panel-actions.log"), "utf8").trim().split("\n")
  .map((l) => +l.split(" ")[0]);
const sec = (i) => r3(i / 30);
const panel = {
  media: 0,
  open: sec(open),
  focus: r3(sec(open) + actions[1] - actions[0]),
  drag1: sec(drags[0][0]), drag1End: sec(drags[0][1]),
  drag2: sec(drags[1][0]), drag2End: sec(drags[1][1]),
  speech: sec(speech),
  volume: sec(volumeDrags[0][0]), volumeEnd: sec(volumeDrags[0][1]),
};

const cursorSvg = '<svg viewBox="0 0 24 36" xmlns="http://www.w3.org/2000/svg">' +
  '<path d="M2 2 L2 28 L8.4 22.2 L12.6 32 L17 30.1 L12.8 20.6 L21.6 20.2 Z" fill="#000" stroke="#fff" stroke-width="2" stroke-linejoin="round"/></svg>';
writeFileSync(at("assets/generated/data.js"),
  `window.HUSH = ${JSON.stringify({ duration, hookClick: timeline.hookClick, panel, cursorSvg })};\n` +
  `window.HUSH_TRACK = ${JSON.stringify(track)};\n`);

// ---- takes, fitted to the length of their scenes -------------------------------
// A take's length varies a little between captures: hold its last frame as needed.
const fit = (name, start, rate) => run(["-i", at(`assets/captures/${name}.mp4`), "-vf",
  `tpad=stop_mode=clone:stop_duration=10,trim=start=${start},setpts=(PTS-STARTPTS)/${rate},fps=30,trim=duration=${duration[name]}`,
  "-c:v", "libx264", "-preset", "slow", "-crf", "14", "-g", "15", "-pix_fmt", "yuv420p", "-an",
  "-movflags", "+faststart", at(`assets/generated/${name}.mp4`)]);
const term = timeline.terminal;
fit("panel", 0, 1);
fit("terminal", term.mediaStart, term.rate);

// ---- soundtrack: the app's own noise generator, plus a music bed ----------------
function keysFor(scenes) {
  const keys = [];
  let start = 0;
  const state = { playing: false, sound: "Brown", cutoff: 500, volume: 0.5 };
  const set = (t, patch) => {
    Object.assign(state, patch);
    keys.push({ t: r3(t), ...state });
  };
  set(0, {});
  for (const scene of scenes) {
    if (scene.id === "hook") set(start + timeline.hookClick, { playing: true });
    if (scene.id === "panel") {
      for (let i = 0; i < Math.min(track.length, Math.round(scene.duration * 30)); i++) {
        const f = track[i];
        if (!f.open) continue;
        const next = { sound: f.sound, cutoff: f.cutoff ?? state.cutoff, volume: f.volume ?? state.volume };
        const changed = next.sound !== state.sound || Math.abs(next.cutoff - state.cutoff) >= 3 ||
          Math.abs(next.volume - state.volume) >= 0.005;
        if (changed) set(start + i / 30 - panel.media, next);
      }
    }
    // The panel stills from "light" on show Brown at 50 % again.
    if (scene.id === "extras") set(start + 0.25, { sound: "Brown", cutoff: 500, volume: 0.5 });
    // The terminal take begins with the app stopped; its commands drive the sound.
    if (scene.id === "terminal") {
      set(start, { playing: false });
      for (const e of term.events) set(start + (e.at - term.mediaStart) / term.rate, e.set);
    }
    if (scene.id === "private" && !state.playing) set(start, { playing: true });
    start += scene.duration;
  }
  return { duration: r3(start), keys };
}

const loudness = (file) => {
  const out = spawnSync(ffmpeg, ["-hide_banner", "-i", file, "-af", "ebur128=peak=true", "-f", "null", "-"],
    { encoding: "utf8" }).stderr;
  const summary = out.slice(out.lastIndexOf("Summary:"));
  return { lufs: +/I:\s+(-?[\d.]+) LUFS/.exec(summary)[1], peak: +/Peak:\s+(-?[\d.]+) dBFS/.exec(summary)[1] };
};

function soundtrack(cut, scenes) {
  const spec = keysFor(scenes);
  const d = spec.duration;
  const keys = at(`assets/generated/keys-${cut}.json`);
  const product = at(`assets/generated/product-${cut}.wav`);
  writeFileSync(keys, JSON.stringify(spec));
  execFileSync(at(".cache/bin/product_sound"), [keys, product]);

  // Music: quiet under the product, rising for the privacy and end cards.
  const m = timeline.music;
  const rise = d - duration.end - duration.private;
  const musicFile = at(m.file);
  const music = at(`assets/generated/music-${cut}.wav`);
  const musicGain = m.demoLufs - loudness(musicFile).lufs;
  const lift = m.endLufs - m.demoLufs;
  run(["-ss", String(m.start), "-t", String(d), "-i", musicFile, "-af",
    `aresample=48000,volume=${musicGain.toFixed(2)}dB,` +
    `volume='pow(10,${lift}*clip((t-${rise.toFixed(2)})/1.6,0,1)/20)':eval=frame,` +
    `afade=t=in:d=1.2,afade=t=out:st=${(d - 2).toFixed(2)}:d=2`,
    "-c:a", "pcm_s24le", music]);

  const productGain = timeline.productLufs - loudness(product).lufs;
  const productChain = `volume=${productGain.toFixed(2)}dB,afade=t=out:st=${(d - 1.6).toFixed(2)}:d=1.5`;
  const mixes = {
    mix: ["-i", product, "-i", music, "-filter_complex",
      `[0]${productChain}[p];[p][1]amix=inputs=2:normalize=0[a]`, "-map", "[a]"],
    nomusic: ["-i", product, "-af", productChain],
  };
  for (const [name, args] of Object.entries(mixes)) {
    const raw = at(`assets/generated/raw-${cut}-${name}.wav`);
    const out = at(`assets/generated/soundtrack-${cut}-${name}.wav`);
    run([...args, "-c:a", "pcm_f32le", raw]);
    // To -16 LUFS with true peaks kept under -1 dBFS.
    const gain = -16 - loudness(raw).lufs;
    run(["-i", raw, "-af", `volume=${gain.toFixed(2)}dB,alimiter=limit=0.74:level=false,aresample=48000`,
      "-t", String(d), "-c:a", "pcm_s16le", out]);
    const l = loudness(out);
    console.log(`${cut}/${name}: ${d}s ${l.lufs} LUFS, peak ${l.peak} dBFS`);
  }
}

// ---- index.html ------------------------------------------------------------------
// HyperFrames wants one root composition per project, so the variant cut is
// written over index.html when asked for, not kept beside it.
function index(cut, scenes) {
  let start = 0;
  const hosts = scenes.map((s) => {
    const host = `      <div id="${s.id}" data-composition-id="${s.id}" data-composition-src="compositions/${s.id}.html" ` +
      `data-start="${r3(start)}" data-duration="${s.duration}" data-track-index="1" data-width="1920" data-height="1080"></div>`;
    start += s.duration;
    return host;
  });
  writeFileSync(at("index.html"), `<!doctype html>
<!-- Written by scripts/build.mjs from timeline.json. Edit those, not this. -->
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=1920, height=1080" />
    <title>Hush launch video${cut === "full" ? "" : " (without the terminal beat)"}</title>
    <link rel="stylesheet" href="assets/style.css" />
    <script src="assets/vendor/gsap.min.js"></script>
    <script src="assets/generated/data.js"></script>
  </head>
  <body>
    <div id="root" data-composition-id="main" data-start="0" data-duration="${r3(start)}" data-width="1920" data-height="1080">
      <div class="ground"></div>
${hosts.join("\n")}
      <audio id="soundtrack" src="assets/generated/soundtrack-${cut}-mix.wav" data-start="0" data-duration="${r3(start)}" data-track-index="2" data-volume="1"></audio>
    </div>
    <script>
      window.__timelines = window.__timelines || {};
      window.__timelines["main"] = gsap.timeline({ paused: true }).set({}, {}, ${r3(start)});
    </script>
  </body>
</html>
`);
}

const cuts = { full: () => true, nocli: (s) => !s.cli };
const chosen = process.argv[2] || "full";
if (!cuts[chosen]) throw new Error(`unknown cut "${chosen}": use full or nocli`);
for (const [cut, keep] of Object.entries(cuts)) soundtrack(cut, timeline.scenes.filter(keep));
index(chosen, timeline.scenes.filter(cuts[chosen]));
