#!/bin/bash
# The library's test files, each in a process of its own (a failing file does not stop the rest), as runtests.jl lists
# them. libtests_each.sh <julia tree> <library tree>: one line per file, PASS or FAIL with its failing tests.
R=$(cd "$(dirname "$0")/../../.." && pwd); J=$R/$1/julia; L=$R/$2
files=$(sed -n 's/^for f in (\(.*\))$/\1/p' "$L/test/runtests.jl" | tr -d '",')
for f in $files; do
  out=$(nice -n 10 "$J" --startup-file=no --project="$L" "$R/experiments/implementation/ft1/one_test_file.jl" "$L/test/$f" 2>&1); rc=$?
  if [ $rc = 0 ]; then echo "PASS $f"; else echo "FAIL $f"; echo "$out" | grep -E 'Test Failed|Error During|Some tests|^ERROR' | head -8 | sed 's/^/    /'; fi
done
