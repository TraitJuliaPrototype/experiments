#!/bin/bash
# m305 (W-196, E-626): the probe cases on a julia tree, with the library (LIB, default TraitWorld) in a depot of its own
# (DEPOT, default wt/m305-depot). The library's image is made first, outside the cases' limits.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:40:00 -- bash <this> <label> <julia tree> [cases...]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; shift 2; J=$T/julia; LIB=$R/${LIB:-TraitWorld}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/m305-depot}:$R/.julia-depot:
L=$H/logs/probes-$label.log
echo "# probes $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $T (built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) TraitWorld $(git -C $LIB log -1 --format=%h) experiments $(git -C $H log -1 --format=%h)$(git -C $H diff --quiet -- . || echo +dirty)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' >> $L 2>&1
nice -n 10 $J --startup-file=no $H/probes.jl $label $LIB "$@" >> $L 2>&1
cat $L
