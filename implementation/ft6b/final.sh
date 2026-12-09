#!/bin/bash
# FT-6b's last round (README): build wt/ft3-julia, then gate n70 eight times and its closures case eight times, the
# staged gate n88, FT-6's probes trimmed, the demonstrators' four programs trimmed, the controls, and the whole gate
# suite with the library's test files. On a compute node:
#     tools-local/onnode.sh -c 32 -t 4:00:00 -- bash experiments/implementation/ft6b/final.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
cd "$R" && tools-local/build.sh wt/ft3-julia > /dev/null 2>&1; tail -1 wt/ft3-julia/tw-build.log
grep -q "BUILD EXIT 0" wt/ft3-julia/tw-build.log || exit 1
[ "${SKIP_N70:-0}" = 1 ] || { bash $H/n70repeat.sh $label gate 8 > /dev/null; bash $H/n70repeat.sh $label closures 8 > /dev/null; }
grep "^gate\|^case\|^  [0-9]" $H/logs/n70-$label.log
bash $H/staged_gates.sh $label
bash $H/probes.sh $label show_default atexit errmsg caught_typed sync > /dev/null 2>&1; grep "^##\|^#" $H/logs/probe-$label.log
bash $H/m-builds.sh $label > /dev/null 2>&1; cat $H/logs/m-builds-$label.log
bash $H/controls.sh $label > /dev/null 2>&1; grep "^(a)\|^(b)\|ended by" $H/logs/controls-$label.log
bash $H/gates_tests.sh $label; grep "^gates:\|^stage gates:\|^FAIL" $H/logs/gates-$label.log; tail -3 $H/logs/libtests-$label.log
