#!/bin/bash
# m305 (W-196, E-627): `../w194/pattern/p_rounds.jl` and `p_rounds_trace.jl` on a julia tree, under 3 GB and PLIMIT
# seconds (default 300) each, with the runtime's trace of the member queue (JULIA_MEMBER_CHECKS_REPORT=2, where the tree
# has it); the library (LIB, default TraitWorld) in a depot of its own (DEPOT, default wt/m305-depot).
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; LIB=$R/${LIB:-TraitWorld}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/m305-depot}:$R/.julia-depot:
L=$H/logs/rounds-$label.log
echo "# rounds $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 (built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' >> $L 2>&1
for p in $H/../w194/pattern/p_rounds.jl $H/p_rounds_trace.jl; do
  n=$(basename $p .jl)
  nice -n 10 $J --startup-file=no -e "
    include(\"$H/../w194/guard.jl\")
    cmd = addenv(\`$J -t 2 --startup-file=no --project=$LIB $p\`, \"JULIA_MEMBER_CHECKS_REPORT\" => \"2\")
    status, peak, dt, out = guarded(cmd; rss_mb = 3000, seconds = ${PLIMIT:-300}, log = \"$H/logs/rounds-$label-$n.log\")
    println(\"$n: \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")
    ls = split(out, '\n')
    notes = count(l -> startswith(l, \"member note: \"), ls)
    left = count(l -> startswith(l, \"member note: \") && endswith(l, \"| left\"), ls)
    println(\"    member notes traced: \", notes, \", left \", left)
    for l in ls; occursin(r\"^(closed_check|p_rounds|member checks|  after|  check [0-9]+:)\", l) && println(\"    \", first(l, 200)); end" >> $L 2>&1
done
cat $L
