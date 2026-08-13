#!/usr/bin/env bash
#
# Rebuilds gauntlet-loop.zip, the uploadable package for Claude apps
# (Settings -> Capabilities -> Skills -> Upload a skill).
#
# Run it after editing anything inside gauntlet-loop/.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/gauntlet-loop.zip"

cd "$ROOT"

if [ ! -f "gauntlet-loop/SKILL.md" ]; then
  echo "error: gauntlet-loop/SKILL.md not found." >&2
  exit 1
fi

rm -f "$OUT"
zip -r -q -X "$OUT" gauntlet-loop -x '*.DS_Store'

echo "built $OUT"
unzip -l "$OUT"
