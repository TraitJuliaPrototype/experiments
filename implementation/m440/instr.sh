#!/bin/bash
# m440 (E-859): instr.jl under `perf stat`, `next` and the fix: instructions and time per new type.   instr.sh
H0=$(cd "$(dirname "$0")" && pwd); W=$(cd $H0/../../.. && pwd); o=$H0/logs/instr.log; echo "node $(hostname) $(date -Is)" > $o
c() { perf stat -x, -e instructions:u,cycles:u $W/$1/julia --startup-file=no -t1 $H0/instr.jl $2 2>&1 >/dev/null | cut -d, -f1 | tr '\n' ' '; }
for r in 1 2 3; do for t in m424-julia m440-julia; do a=($(c $t 1000)); b=($(c $t 201000)); echo "$t $(git -C $W/$t rev-parse --short HEAD): per new type $(( (b[0]-a[0])/200000 )) instructions, $(( (b[1]-a[1])/200000 )) cycles" >> $o; done; done; cat $o
