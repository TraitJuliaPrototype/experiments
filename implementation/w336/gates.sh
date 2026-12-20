#!/bin/bash
# w336 (E-688): the stage's gates n136 to n138 from this experiments tree (run_all.sh runs the workspace's own
# gates), on one julia tree and one tree of the library; logs/gates-<label>.log (a line per gate, then its output).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia; G=$H/../gates
export JULIA_DEPOT_PATH=$R/wt/w336-depot/gates-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/gates-$label.log
echo "# gates $label $(date -Is) $(hostname) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
for g in ${GATES:-n136_member_composite_session n137_member_wide_entry_session n138_member_composite_build}; do
  s=$(date +%s); out=$(nice -n 10 $J --startup-file=no --project=$LIB $G/$g.jl 2>&1); rc=$?
  [ $rc = 0 ] && echo "PASS $g ($(( $(date +%s) - s )) s)" >> $L || echo "FAIL $g (exit $rc, $(( $(date +%s) - s )) s)" >> $L
  echo "$out" | grep -vE '^\s+(flow:|forgotten:)' | tail -40 | sed 's/^/    /' | cut -c1-300 >> $L
done
cat $L
