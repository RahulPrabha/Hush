#!/bin/bash
# Runs the pinned HyperFrames CLI with telemetry and update checks off, and with
# its browser and settings kept inside launch-video/ (never in your home folder).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export HYPERFRAMES_NO_TELEMETRY=1 DO_NOT_TRACK=1 HYPERFRAMES_NO_UPDATE_CHECK=1
export HYPERFRAMES_CACHE_DIR="$ROOT/.cache/hyperframes"
export HYPERFRAMES_CONFIG_DIR="$ROOT/.cache/config"
export HYPERFRAMES_NO_CAPTURE_DOTENV=1
# No hosted service is used; don't let a key from the shell switch one on.
unset HEYGEN_API_KEY HYPERFRAMES_API_KEY HEYGEN_ACCESS_TOKEN GEMINI_API_KEY OPENROUTER_API_KEY
cd "$ROOT"
exec "$ROOT/node_modules/.bin/hyperframes" "$@"
