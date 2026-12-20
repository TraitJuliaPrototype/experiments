#!/bin/bash
# w336b (E-698): the probe table on one julia tree and the library: each way of prog/cases.jl in a fresh process, and
# the review's prog/nsp347.jl nspfirst (open issue 347, kept as the review left it), twice.
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> <label> <julia tree> <library tree> [way ...]
# Log: logs/cases-<label>.log (grep `cases: <way>:`, `variants: nspfirst:`).
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w336b-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
mkdir -p $H/logs; L=$H/logs/cases-$label.log
echo "# cases $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)" > $L
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
WAYS=${@:-ct342 which342 rt342 pc342 ctnest342 ctnsp342 nspwide nspalt vawide boxwide c197 c197ctl uvbound uvboundok uvlocal uvlocaldyn twosets twosetsdyn twosetsnest twosetsfail good nspfirst}
for w in $WAYS; do
  if [ $w = nspfirst ]; then
    for k in 1 2; do
      JULIA_MEMBER_CHECKS_REPORT=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w336-review/prog/nsp347.jl nspfirst 2>&1 | grep -E '^variants: nspfirst: [0-9r]|^member checks' | cut -c1-700 >> $L
    done
  else
    JULIA_MEMBER_CHECKS_REPORT=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/cases.jl $w 2>&1 | grep -E '^cases: |^member checks|ERROR|error' | head -5 | cut -c1-900 >> $L
  fi
  echo "  exit ${PIPESTATUS[0]} ($w)" >> $L
done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
