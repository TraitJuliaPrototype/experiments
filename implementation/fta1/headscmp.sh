#!/bin/bash
# FT-A1 (E-593): could join's cost on dispatch's state against the heads' build: every method's fast path and interference
# list after the same load (the forks; the library alone) on julia `next` (the heads, the present mechanism) and on the
# stage's switch, compared by statecmp.jl (A the heads, B the switch: "cost" counts the fast paths only the switch clears).
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
D=$R/experiments/implementation/ftl-load-review/statediff/dump.jl; O=$H/logs/headscmp-$label; mkdir -p $O; L=$H/logs/headscmp-$label.txt
echo "# headscmp $label $(date -Is) $(hostname) | heads julia-next $(git -C $R/julia-next log -1 --format=%h), stage wt/fta1-julia $(git -C $R/wt/fta1-julia log -1 --format=%h), TraitWorld wt/fta1-tw (both)" > $L
for e in "lib $R/wt/fta1-tw TraitWorld" "forks $H/env-forks CSV DataFrames"; do
  set -- $e; ld=$1; P=$2; shift 2
  JULIA_DEPOT_PATH=$R/wt/fta1-depot-next:$R/.julia-depot: nice $R/julia-next/julia --startup-file=no --project=$P $D $O/heads-$ld.txt "$@" > /dev/null 2>&1
  JULIA_DEPOT_PATH=$R/wt/fta1-depot-next:$R/.julia-depot: nice $R/julia-next/julia --startup-file=no --project=$P $D $O/heads-$ld.txt "$@" >> $L 2>&1
  JULIA_MEMBERSHIP_MOVE1=11 JULIA_DEPOT_PATH=$R/wt/fta1-depot:$R/.julia-depot: nice $R/wt/fta1-julia/julia --startup-file=no --project=$P $D $O/switch-$ld.txt "$@" >> $L 2>&1
  echo "## $ld: heads (A) against the switch (B): $(nice $R/wt/fta1-julia/julia --startup-file=no $H/statecmp.jl $O/heads-$ld.txt $O/switch-$ld.txt)" >> $L
  nice $R/wt/fta1-julia/julia --startup-file=no $H/statecmp.jl $O/switch-$ld.txt $O/heads-$ld.txt list | grep 'stale fast path' | sed 's/stale fast path/cleared by the switch only/' | head -30 > $O/cost-$ld.txt
  nice $R/wt/fta1-julia/julia --startup-file=no $H/statecmp.jl $O/heads-$ld.txt $O/switch-$ld.txt list | grep 'missing interference' > $O/missing-$ld.txt
  rm -f $O/heads-$ld.txt $O/switch-$ld.txt
done
cat $L
