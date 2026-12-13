#!/bin/bash
# FT-A1 after the review (b5): the library's ownership tests, then the review's probes Q1 to Q7 on the stage's trees
# (fta1-review/run.sh, the stage's depot).   tools-local/onnode.sh -c 4 -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
export JULIA_DEPOT_PATH=$R/wt/fta1-depot:$R/.julia-depot:
J=$R/wt/fta1-julia/julia; L=$H/logs/probes-$label.log
echo "# probes $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fta1-julia log -1 --format=%h)$(git -C $R/wt/fta1-julia diff --quiet || echo +dirty) TraitWorld $(git -C $R/wt/fta1-tw log -1 --format=%h)$(git -C $R/wt/fta1-tw diff --quiet || echo +dirty)" > $L
echo "## ownership.jl" >> $L
nice $J --startup-file=no --project=$R/wt/fta1-tw -e 'using Test, TraitWorld; @testset "ownership" begin include(ARGS[1]) end' $R/wt/fta1-tw/test/ownership.jl >> $L 2>&1
echo "## ownership.jl exit $?" >> $L
F=$H/../fta1-review
export DEPOT=wt/fta1-depot
for spec in "11|r5|q2.jl|tw|direct default;direct strict;cand default;cand strict;sub default;sub strict;family default;family strict;abstract default;abstract strict;instance default;instance strict" \
            "11|r5|q3.jl|tw|owner-first;owner-last;names" \
            "11 0|r5|q6.jl|tw|" "11 0|r5|q5b.jl|tw|memory;callable" \
            "11 7 0|r5|q1.jl|impl|o1;o2" "11 7 0|r5|q7.jl|impl|promote;nopromote"; do
  IFS='|' read -r masks lab p proj args <<< "$spec"
  IFS=';' read -r -a A <<< "$args"
  echo "## $p" >> $L
  MASKS="$masks" bash $F/run.sh $lab $p $proj "${A[@]}" >> $L 2>&1
done
grep -E "^(#|## |Q[0-9]|Test Summary|ownership|.*Pass|.*Fail|.*Error)" $L
