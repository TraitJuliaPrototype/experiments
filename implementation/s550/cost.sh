#!/bin/bash
# E-943: the cost of the report, with and without it (b5s1 0624bcd): user instructions, 10^9, five runs each, the least and
# the greatest. (a) loads: nothing, the library, the four demonstrators' packages, the table program; (b) prog/cost.jl.
#     TW_ROOT=<root whose TraitWorld has the report> tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/env.sh"; L=$H/logs/cost${1:+-$1}.log; W=$R/wt; O=$(mktemp -d); PR=$(cd -P $W/.. && pwd)
awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $O/t.csv
echo "# cost | $(head_ with) | $(head_ without) | load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
root() { case $1 in with) echo $PR/wt/s550-root ;; without) echo $PR ;; esac; }
set_() { export JULIA_DEPOT_PATH=$PR/wt/s550-depot-cost-$1:$PR/.julia-depot:; unset JULIA_LOAD_PATH; P=$(root $1)/experiments/implementation/w156/env_demo; A=$PR/experiments/implementation/w135/apps; }
M='include(ARGS[1]); exit(main(ARGS[2:end]))'; DEMO='using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations'
count() { local n=$1 b=$2; shift 2; local v=; for k in 1 2 3 4 5; do perf stat -x, -e instructions:u -o $O/ps $J --startup-file=no --project=$P "$@" > $O/out 2>&1 || { echo "failed: $n $b"; head -5 $O/out; } >> $L
  v="$v $(grep instr $O/ps | cut -d, -f1)"; done; echo "$n | $b |$(echo $v | tr ' ' '\n' | sort -n | awk '{a[NR]=$1} END {printf " %.4f .. %.4f", a[1]/1e9, a[NR]/1e9}')" >> $L; }
for b in with without; do set_ $b; $J --startup-file=no --project=$P -e "$DEMO" > $O/pre 2>&1; $J --startup-file=no --project=$P -e "print(pathof(Base.require(Main, :TraitWorld)))" >> $L; echo >> $L; done
for b in without with; do set_ $b
  count "start" $b -e 'nothing'; count "using TraitWorld" $b -e 'using TraitWorld'; count "the demonstrators' packages" $b -e "$DEMO"
  count "the table program" $b -e "$M" $A/table.jl $O/t.csv
  for c in "none 0" "none 300" "plain 300" "closed 300" "twins 300" "member 300"; do count "cost.jl $c" $b $H/prog/cost.jl $c; done; done
sort -s -t'|' -k1,1 $L | grep '|' | grep -v '^#' > $O/s; { grep -v ' | with\(out\)\? | ' $L; cat $O/s | grep ' | with'; } > $O/f; cp $O/f $L; rm -rf $O; cat $L
