#!/bin/bash
# FT-A1: the stage's probes on the stage's julia: probe 1 (four cases), probe 4 in a session (the switch, the shadow log),
# probe 4 as images and in a session under the move-1 modes 0, 7, 11.
#     tools-local/onnode.sh -c 4 -t 0:45:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia
bash $H/probe.sh $H/probes/p1.jl $label "default sub" "default direct" "strict sub" "strict direct" > /dev/null
MOVE1=11 bash $H/probe.sh $H/probes/p4.jl $label-11 > /dev/null
MOVE1=7 JULIA_MEMBERSHIP_SHADOW_LOG=1 bash $H/probe.sh $H/probes/p4.jl $label-7 > /dev/null
L=$H/logs/p4i-$label.log
export JULIA_DEPOT_PATH=$R/wt/fta1-depot-p4i:$R/.julia-depot:
echo "# p4i $label $(date -Is) $(hostname) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty)" > $L
nice $J --startup-file=no --project=$R/experiments/implementation -e 'push!(LOAD_PATH, ARGS[1]); using P4D, P4A' $H/probes/pkgs >> $L 2>&1
for m in 0 7 11; do for w in image session; do
  JULIA_MEMBERSHIP_MOVE1=$m JULIA_MEMBERSHIP_SHADOW_LOG=1 nice $J --startup-file=no --project=$R/experiments/implementation $H/probes/p4i.jl $w >> $L 2>&1
done; done
L1=$H/logs/p1i-$label.log
export JULIA_DEPOT_PATH=$R/wt/fta1-depot-p1i:$R/.julia-depot:
echo "# p1i $label $(date -Is) $(hostname) | julia $JT $(git -C $R/$JT log -1 --format=%h)$(git -C $R/$JT diff --quiet || echo +dirty)" > $L1
JULIA_TW_PAIR_LOG=$H/logs/p1i-pairs-$label.txt nice $J --startup-file=no --project=$R/wt/fta1-tw -e 'push!(LOAD_PATH, ARGS[1]); using PA1, PC1, PB1' $H/probes/pkgs >> $L1 2>&1
echo "pair log at PB1's precompile: $(cut -c1-200 $H/logs/p1i-pairs-$label.txt 2>/dev/null)" >> $L1
for m in default strict; do nice $J --startup-file=no --project=$R/wt/fta1-tw $H/probes/p1i.jl $m >> $L1 2>&1; done
for f in $H/logs/p1i-$label.log $H/logs/p1-$label.log $H/logs/p4-$label-11.log $H/logs/p4-$label-7.log $L; do echo "=== $(basename $f)"; grep -vE '^\s*$' $f | cut -c1-330; done
