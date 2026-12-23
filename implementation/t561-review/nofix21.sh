#!/bin/bash
# the wrong seeds of no-1001-9000, with jl_could_join's proposed repair emulated
source "$(dirname "$0")/env.inc"; cd $H; o=logs/nofix-21-$ARM.log; header > $o
grep -aoE '^seed [0-9]+ WRONG' logs/no-1001-9000-$ARM.log logs/no-1-640-$ARM.log -h | awk '{print $2}' | sort -un | xargs -P 6 -I{} timeout 600 $J nofix.jl {} {} >> $o 2>&1; cut -c1-300 $o
