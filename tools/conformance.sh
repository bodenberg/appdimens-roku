#!/bin/sh
# Checks this library against the shared cases of the AppDimens family (every platform answers the same ones).
#   npm run conformance                                # fetches the pinned kit from github.com/bodenberg/appdimens
#   npm run conformance -- --show 10                   # options of the kit's run.py: --show N, --suite NAME
#   APPDIMENS_HUB=../appdimens npm run conformance     # uses a local copy of the hub
set -e

# Commit of the hub whose conformance/ folder is used. Move it when the shared standard changes.
KIT_COMMIT=8d663496d48a4158c520dcd242d474662157d1d5

root=$(cd "$(dirname "$0")/.." && pwd)
hub=${APPDIMENS_HUB:-}
if [ -z "$hub" ]; then
  hub="$root/build/hub"
  [ -d "$hub/.git" ] || git init -q "$hub"
  if [ "$(git -C "$hub" rev-parse -q --verify HEAD || true)" != "$KIT_COMMIT" ]; then
    git -C "$hub" fetch -q --depth 1 https://github.com/bodenberg/appdimens "$KIT_COMMIT"
    git -C "$hub" checkout -q --detach FETCH_HEAD
  fi
fi
python3 "$hub/conformance/run.py" "$@" -- node "$root/tests/conformance.mjs"
