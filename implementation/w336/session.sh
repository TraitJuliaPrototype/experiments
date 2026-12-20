#!/bin/bash
# w336 (E-687): prog/positions.jl's ways in a session, each in a fresh process, on one julia tree and library tree.
#     tools-local/onnode.sh -c 4 -m 16G -t 0:30:00 -- bash <this> <label> <julia tree> <library tree> [way ...]
# logs/positions-<label>.log (grep `positions: <way>:`)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w336-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
mkdir -p $H/logs; L=$H/logs/positions-$label.log
echo "# positions $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for w in ${@:-uarg ufield tfield vecw nested vafw vagw nspw vldyn tvdyn vecdyn vagwthen vlthen good plainpos}; do
  W336_TYPED=${W336_TYPED:-1} timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/positions.jl $w 2>&1 | cut -c1-1200 >> $L
  echo "  exit ${PIPESTATUS[0]}" >> $L
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
