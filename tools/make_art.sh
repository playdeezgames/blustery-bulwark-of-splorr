#!/usr/bin/env bash
# OpenGame page art in assets/opengame/: a 1920x1080 banner (also the gallery card) and five gallery
# shots, real frames from the dump tests drawn at 5x (384x216 is exactly 16:9). Uploads nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT
dump() { # test name, then -define arguments; each has its own binary so they can run side by side
	local name="$1"
	shift
	odin test src/game -collection:tggd=src -out:"$D/$name.bin" -define:ODIN_TEST_THREADS=1 "$@" -define:ODIN_TEST_NAMES="game.$name" >"$D/$name.log" 2>&1 || { cat "$D/$name.log" >&2; return 1; }
}
pids=()
dump test_dump_town -define:DUMP_TOWN="$D/town" & pids+=($!)
dump test_dump_fight -define:DUMP_FIGHT="$D/fight.ppm" & pids+=($!)
dump test_dump_magic -define:DUMP_MAGIC="$D/magic" & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done
pids=()
dump test_dump_supplies -define:DUMP_SUPPLIES="$D/supplies" & pids+=($!)
dump test_dump_giant -define:DUMP_GIANT="$D/giant" & pids+=($!)
for p in "${pids[@]}"; do wait "$p"; done
python3 -I tools/make_art.py "$D" assets/opengame
