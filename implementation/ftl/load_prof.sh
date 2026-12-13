#!/bin/bash
# FT-L item 3: the library's load profiled on a julia tree. One job: warm-up (writes the image), the per-replay log,
# the invalidation log, 3 timed fresh processes, 3 with the walk's invalidation off (a control for measurements).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> [julia tree] [TraitWorld tree]
H=$(cd "$(dirname "$0")" && pwd); W=/p/projects/coen/julia-trait-bound
source "$W/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
T=${2:-wt/ftl-julia}; J=$W/$T/julia; LIB=$W/${3:-wt/ftl-tw}
export JULIA_DEPOT_PATH=$W/wt/ftl-depot-load-$1:$W/.julia-depot:
L=$H/logs/loadprof-$1.txt
echo "# loadprof $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) julia $T $(git -C $W/$T rev-parse --short=10 HEAD)$(git -C $W/$T diff --quiet || echo +dirty) TraitWorld $(git -C $LIB rev-parse --short HEAD); product, strict off, threads $JULIA_NUM_THREADS" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > $H/logs/loadprof-$1-warm.txt 2>&1 || echo "warm-up failed" >> $L
JULIA_MEMBERSHIP_REPLAY_LOG=1 JULIA_MEMBERSHIP_LOG=1 nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' 2> $H/logs/replay-$1.log
echo "## invalidations" >> $L
nice -n 10 $J --startup-file=no --project=$LIB $H/inval.jl >> $L 2>&1
F='t = time(); using TraitWorld; t = time() - t; st(i) = Int(ccall(:jl_membership_stat, Csize_t, (Cint,), i)); print(round(t, digits = 3), " s; replays ", st(1), " specs ", st(4), " caches ", st(5))'
echo "## timed (walk on)" >> $L
for i in 1 2 3; do nice -n 10 $J --startup-file=no --project=$LIB -e "$F" >> $L 2>&1; echo >> $L; done
echo "## timed (the walk's invalidation off: jl_set_membership_walk_invalidates(0))" >> $L
for i in 1 2 3; do nice -n 10 $J --startup-file=no --project=$LIB -e "ccall(:jl_set_membership_walk_invalidates, Cvoid, (Cint,), 0); $F" >> $L 2>&1; echo >> $L; done
echo "# after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
