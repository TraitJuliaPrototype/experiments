#!/bin/bash
# w336 (E-687): prog/extra.jl (an intersection and a type value at the set), prog/reflect.jl (a call at top level after
# reflection, open issue 342), prog/c197.jl (a member of a Union with a type variable, compiler C-197) and dbg/vacache.jl (the method cache's live entries of the vararg's and the @nospecialize
# method after each call), on one julia tree and the library tree.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree> <library tree>
# logs/extra-<label>.log, logs/reflect-<label>.log, logs/c197-<label>.log, logs/vacache-<label>.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w336-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)"; }
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
L=$H/logs/extra-$label.log; hdr extra > $L
for w in allfw tyfw allgw tygw; do timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/extra.jl $w 2>&1 | cut -c1-400 >> $L; done
L=$H/logs/reflect-$label.log; hdr reflect > $L
for w in reflect plain; do timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/reflect.jl $w 2>&1 | cut -c1-300 >> $L; done
L=$H/logs/c197-$label.log; hdr c197 > $L
timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/c197.jl 2>&1 | cut -c1-300 >> $L
L=$H/logs/vacache-$label.log; hdr vacache > $L
for w in vafw vagw nspw; do JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/dbg/vacache.jl $w 2>&1 | grep -v '^  ' | cut -c1-400 >> $L; done
cat $H/logs/extra-$label.log $H/logs/reflect-$label.log $H/logs/c197-$label.log $H/logs/vacache-$label.log
