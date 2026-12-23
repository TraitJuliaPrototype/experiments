#!/bin/bash
# m424 (E-794): instructions of one plain application made at run time, on the two trees.   instr.sh
M=$(cd "$(dirname "$0")" && pwd); source $M/common.sh; B=${BASE:-$R/wt/w352c-julia}
count() { perf stat -x, -e instructions:u $1/julia --startup-file=no $M/instr.jl $2 $3 2>&1 | grep instructions | cut -d, -f1; }
(JT=$B; ARM=$(basename $JT); header; JT=$R/wt/m424-julia; ARM=$(basename $JT); header
for k in Vector Pl Dict; do for t in $B $JT; do a=$(count $t $k 1000); b=$(count $t $k 20001000)
  echo "$k $(basename $t): $(((b - a) / 20000000)) instructions an application ($a, $b)"; done; done) > $M/logs/instr.log
