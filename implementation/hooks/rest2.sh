#!/bin/bash
# The reductions, the code the tools meet, Symbolics again, and new work after each load, three runs each.
source "$(dirname "$0")/common.sh"
jl n $H/split.jl > $L/split-n.log 2>&1
for b in n; do for t in enzyme mooncake; do for w in callable box; do jl $b $H/min.jl $t $w > $L/min-$b-$t-$w.log 2>&1; done; done; done
jl n $H/symb.jl > $L/symb-n.log 2>&1
jl r $H/symb.jl > $L/symb-r.log 2>&1
for i in 1 2 3; do for t in none ForwardDiff Enzyme Mooncake Symbolics; do for b in n r; do jl $b $H/inval.jl $t time trait > $L/after-$b-$t-$i.log 2>&1; done; done; done
grep -h -E '^primal|^gradient|^ERROR' $L/min-*.log
for f in $L/min-*.log; do echo "$(basename $f .log): $(grep -E '^gradient|^ERROR' $f | cut -c1-200)"; done
for f in $L/after-*.log; do echo "$(basename $f .log): $(grep '^TIMES' $f | sed 's/.*load=\([^ ]*\) first-after-load=\([^ ]*\) new-trait-after-load=\([^ ]*\)/load=\1 again=\2 new=\3/')"; done
