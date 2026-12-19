#!/bin/bash
# fc1-review: every probe on julia fc1 (3e65f9e96e) and next (69996fbfb2), one after another (one job, 4 cores).
#     tools-local/onnode.sh -c 4 -m 32G -t 1:30:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); label=${1:-r1}
G=$H/../gates
for JT in wt/fc1-julia julia-next; do
  t=$(basename $JT)
  bash $H/run.sh p1-$t-$label $JT $H/p1_cycles.jl
  bash $H/run.sh p2-$t-$label $JT $H/p2_split.jl
done
PROJ=none bash $H/run.sh $label wt/fc1-julia $H/p3_order.jl
JULIA_RECORD_SESSION=1 bash $H/run.sh $label wt/fc1-julia $H/p4_isft.jl
PROJ=none bash $H/run.sh n113-next-$label julia-next $H/p6_gates_next.jl $G/n113_marking_order.jl
bash $H/run.sh n115-next-$label julia-next $H/p6_gates_next.jl $G/n115_ambiguous_lookup.jl
JULIA_RECORD_SESSION=1 bash $H/run.sh $label wt/fc1-julia $H/p5_weakref.jl
