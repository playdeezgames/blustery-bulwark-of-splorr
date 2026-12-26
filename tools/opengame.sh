#!/usr/bin/env bash
# Builds the shipping wasm into build/opengame/ for OpenGame (opengame.json's build.command and output).
# Same as the Pages build, minus the parts of web/index.html marked pages:start to pages:end: the footer
# (the user's rule, December 11, 2026: OpenGame's sandboxed frame blocks links, and the credits, the AI
# statement and Start over are on the in-game About screen) and the LootLocker feedback form.
# Does not commit, push or deploy.
set -euo pipefail
cd "$(dirname "$0")/.."
tools/build.sh --size >/dev/null
rm -rf build/opengame
mkdir -p build/opengame
cp -r build/web/. build/opengame/
rm build/opengame/lootlocker.js
python3 -I - build/opengame/index.html <<'PY'
import re, sys
p = sys.argv[1]
s = open(p).read()
for what, pattern, new, want in (
    ("pages-only parts", r"[ \t]*(?:<!--|//) pages:start.*?pages:end(?: -->)?\n", "", 5),
    ("footer height", r"100vh - 40px", "100vh", 2),
    ("footer height on short screens", r"100vh - 24px", "100vh", 2),
):
    s, n = re.subn(pattern, new, s, flags=re.S)
    if n != want:
        sys.exit(f"opengame.sh: {what}: {n} found in index.html, not {want}")
for left in ("feedback", "restart-link", "LootLocker", "http"):
    if left in s:
        sys.exit(f"opengame.sh: '{left}' is still in the OpenGame page")
open(p, "w").write(s)
PY
echo "build/opengame/ ready: $(du -sh build/opengame | cut -f1)"
