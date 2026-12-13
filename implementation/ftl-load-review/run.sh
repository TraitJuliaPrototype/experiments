#!/bin/bash
# The review's probes on julia ftl-load under the cut's masks, as images and in a session.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> [julia tree] [masks]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound; P=$(cd "$H/.." && pwd)
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-load-julia}; J=$W/$T/julia
export JULIA_DEPOT_PATH=$W/wt/ftl-load-review-depot-$1:$W/.julia-depot:
L=$H/logs/probes-$1.txt
echo "# probes $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)" > $L
nice -n 10 $J --startup-file=no --project=$P -e 'push!(LOAD_PATH, joinpath(ARGS[1], "pkgs")); using RD, RA, RB, RA2, RA3, RC' $H > $H/logs/precompile-$1.txt 2>&1
for c in ${3:-0 5 15 2 8}; do
  for m in R1 R2 R4 R5 R6; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$P $H/r.jl $m >> $L 2>&1; done
done
for m in R2s R4s R5s R6s; do nice -n 10 $J --startup-file=no --project=$P $H/r.jl $m >> $L 2>&1; done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
for c in 0 15; do for o in DAB DB; do FTL_CUT=$c nice -n 10 $J --startup-file=no --project=$P $H/diag.jl $o >> $H/logs/diag-$1.txt 2>&1; done; done
cat $H/logs/diag-$1.txt
