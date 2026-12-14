#!/bin/sh
# ============================================================
# run_tests.sh - Escape the Cellar: scripted test runner (QUALITY 1)
# Group AssMB | CMSC 131 | Quality lane (Moscoso)
#
# Runs PROGRAM once per tests/NAME.input, keeps only the lines that
# start with a CONTRACT B marker, and diffs them with NAME.expected.
# A missing .expected or a nonzero exit from PROGRAM also fails, so a
# game that prints the right lines and then crashes cannot pass.
# Exits 1 if any test failed. From the repo root:
#
#   sh tests/run_tests.sh ./escape
#   sh tests/run_tests.sh "python3 tests/ref_game.py"
# ============================================================
[ -n "$1" ] || { echo "usage: sh $0 PROGRAM" >&2; exit 2; }
dir=$(dirname "$0")
tmp=$(mktemp) || exit 2
raw=$(mktemp) || exit 2
trap 'rm -f "$tmp" "$raw"' EXIT
pass=0
fail=0
for f in "$dir"/*.input; do
    [ -e "$f" ] || continue
    name=$(basename "$f" .input)
    out="$dir/$name.expected"
    # $1 unquoted on purpose: PROGRAM may be a command with arguments
    $1 < "$f" > "$raw"
    status=$?
    tr -d '\r' < "$raw" | grep -E '^\[(ACTIONS|BAD|OK|HINT|CODE|DARK|DEAD|RESTART|WIN)\]' > "$tmp"
    [ "$status" -eq 0 ] || echo "$name: program exited with status $status"
    if [ "$status" -eq 0 ] && [ -f "$out" ] && tr -d '\r' < "$out" | diff - "$tmp"; then
        echo "PASS $name"
        pass=$((pass + 1))
    else
        [ -f "$out" ] || echo "missing $out"
        echo "FAIL $name"
        fail=$((fail + 1))
    fi
done
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
