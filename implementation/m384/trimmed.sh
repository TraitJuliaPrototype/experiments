#!/bin/bash
# The plain trimmed build: tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/m384-exp/implementation/m384/trimmed.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1
JT=$(cd "$1" && pwd); L=$2; out=$H/logs/trimmed-$L.log; ulimit -c 0; J=${JX:-$JT/usr/bin/julia}; O=$(mktemp -d)
export JULIA_DEPOT_PATH=$R/wt/m384-depot-trim-$L:
LIB=$JT/usr/lib
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet || echo +dirty)"
for keep in 0 1; do export TRIM_KEEP=$keep; echo "=== the program holds instances: $keep"
  $R/experiments/tools/oracles/lim.sh 900 16 -- $J -t 1 -J $LIB/julia/${SYS:-sys.so} --startup-file=no --history-file=no --output-o $O/p.a --output-incremental=no \
    --strip-ir --strip-metadata --experimental --trim=safe $JT/test/trimming/juliac-buildscript.jl $H/trimmed.jl --output-exe true 2>&1 | cut -c1-240 | head -60
  cc -o $O/p -Wl,--whole-archive $O/p.a -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia $($J --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs) -ljulia-internal${JX:+-debug}
  echo "bytes $(stat -c %s $O/p), object $(stat -c %s $O/p.a)"; timeout 60 $O/p 2>&1 | cut -c1-200 | head -30; echo "exit ${PIPESTATUS[0]}"; done; } > $out 2>&1
rm -rf $O
