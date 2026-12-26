#!/bin/bash
# proxy.sh [n]: README §12. The target's build, each round timed, with every noted instance inferred again (PROXY=0) and with only those that read a set that grew
# (PROXY=1), by turns, n times; then `late1` and the probes of ../kept-review/trim with PROXY=1, each binary against its session
#   tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <here>/proxy.sh 3
H=$(cd "$(dirname "$0")/.." && pwd); source $H/built.sh; source $H/env.sh; head_of; P=$W/target-$ARM; S=$H/proxy/juliac-buildscript.jl
for x in 0 1; do mkdir -p $P/proxy$x; cp $R/wt/sc2-root/work/*.csv $P/proxy$x/; done
for i in $(seq ${1:-3}); do for x in 0 1; do cd $P/proxy$x; echo "== PROXY=$x run $i load $(cut -d' ' -f1 /proc/loadavg)"
  PROXY=$x SCRIPT=$S $J --startup-file=no --project=$P/env $H/target.jl $P/proxy$x > out 2>&1; grep "^PROXY" decay-built.log; grep "^BUILD\|^pictures" out | uniq -c; done; done
for f in $H/probes/late1.jl $H/../kept-review/trim/*.jl; do PROXY=1 DRIVER=$S $J --startup-file=no --project=$TWP $H/trim.jl $f 2>&1 | grep "^==\|same\|DIFF" | cut -c1-200; done
