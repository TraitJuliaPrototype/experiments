#!/bin/bash
# W-194 (E-622): the pattern's probes on a julia tree, each under a memory and a time limit (../guard.jl): the member
# queue (p_member.jl), the closed build's rounds (p_rounds.jl), with the library (LIB, default TraitWorld) in a depot of
# its own (DEPOT); the shape `closure` (../shapes.jl), Julia's queue of function values made by `new`.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia; LIB=$R/${LIB:-TraitWorld}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/w194-depot}:$R/.julia-depot:
L=$H/../logs/pattern-$label.log; [ -n "${PROBES:-}" ] && L=$H/../logs/pattern-$label-run-$(echo $PROBES | tr " " -).log
echo "# pattern $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $2 $(git -C $T log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
# the library's image first, outside the probes' limits
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' >> $L 2>&1
for p in ${PROBES:-p_member p_rounds}; do
  nice -n 10 $J --startup-file=no -e "
    include(\"$H/../guard.jl\")
    status, peak, dt, out = guarded(\`$J -t 2 --startup-file=no --project=$LIB $H/$p.jl\`; rss_mb = 4000, seconds = ${PLIMIT:-120}, log = \"$H/../logs/pattern-$label-$p.log\")
    println(\"$p: \", status, \", \", round(dt, digits = 1), \" s, peak \", peak, \" MB\")
    for l in split(out, '\n'); occursin(r\"^(use|before|closed_check|p_|  after|  check)\", l) && println(\"    \", l); end" >> $L 2>&1
done
[ "${SHAPES:-1}" = 1 ] && nice -n 10 $J --startup-file=no $H/../probe_shapes.jl $label-closure closure >> $L 2>&1
cat $L
