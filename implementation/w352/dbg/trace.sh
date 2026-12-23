#!/bin/bash
# w352 (finding 352): one way of prog/p352.jl with the runtime's trace (JULIA_MEMBER_TRACE=1, a debugging build only),
# filtered to the instances of the case: logs/trace-<label>-<way>.log
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <label> <julia tree> <library tree> <way>
H=$(cd "$(dirname "$0")/.." && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; w=$4
export JULIA_DEPOT_PATH=$R/wt/w352-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/trace-$label-$w.log
echo "# trace $label $w $(date -Is) $(hostname) | julia ${T#$R/} built $($T/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
JULIA_MEMBER_TRACE=1 JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $T/julia --startup-file=no --project=$LIB $H/prog/p352.jl $w 2>&1 \
  | grep -a -E 'p352|thunk|nspf|nsp\(|nsf|run1|func|unboxed|failed-user|again 1|member note|member checks|Main\.' | cut -c1-400 >> $L
cat $L | head -${HEAD:-120}
