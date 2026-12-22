#!/bin/bash
# E-782: tools-local/onnode.sh -c 16 -t 30:00 -m 40G -- bash wt/m384r-exp/implementation/m384-review/trimmed.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(cd "$1" && pwd); L=$2; J=$JT/usr/bin/julia; O=$R/wt/m384r-depot/trim-$L; mkdir -p $O; LIB=$JT/usr/lib
BS=$JT/test/trimming/juliac-buildscript.jl; [ -f $BS ] || BS=$(find $JT/contrib/juliac $JT/usr/share/julia -maxdepth 3 -name 'juliac-buildscript.jl' | head -1)
export JULIA_DEPOT_PATH=$O/depot:
FL=$($J --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs)
one() { export TRIM_V=$1; echo "=== program $1"
  timeout -s KILL 600 $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --output-o $O/$1.a --output-incremental=no --strip-ir --strip-metadata \
    --experimental --trim=safe $BS $H/trimmed.jl --output-exe true 2>&1 | grep -v "^Trim verify counted" | cut -c1-240 | head -30
  cc -o $O/$1 -Wl,--whole-archive $O/$1.a -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia $FL -ljulia-internal
  timeout 60 $O/$1 2>&1 | cut -c1-200 | head -30; echo "exit ${PIPESTATUS[0]}"; }
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)"; } > $H/logs/trimmed-$L.log
for v in 1 2 3 4; do one $v > $O/$v.log 2>&1 & done; wait; cat $O/[1-4].log >> $H/logs/trimmed-$L.log
# what the crashing binary holds in the place of the shared empty memory
[ -x $O/1 ] && gdb -q -batch -ex "handle SIGUSR1 SIGUSR2 nostop noprint pass" -ex run -ex "bt 12" -ex "call (void)jl_(jl_an_empty_memory_any)" -ex "print *(jl_genericmemory_t*)jl_an_empty_memory_any" --args $O/1 2>&1 | grep -v "Thread" | cut -c1-300 | tail -30 >> $H/logs/trimmed-$L.log
