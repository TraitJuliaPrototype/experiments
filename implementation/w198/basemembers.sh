#!/bin/bash
# w198 (W-198, E-640): basemembers.jl and the session probes (prog/eqprobes.jl, prog/supereq.jl) on one julia tree and one tree of the
# library; logs/basemembers-<label>.log
#     tools-local/onnode.sh -c 4 -m 8G -t 0:30:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w198-depot-probe-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/basemembers-$label.log
echo "# basemembers $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo '+changes')" > $L
for lib in 1 0; do
  echo "== eqprobes LOAD_LIBRARY=$lib" >> $L
  LOAD_LIBRARY=$lib timeout 600 nice -n 10 $J -t 1 --startup-file=no --project=$LIB $H/prog/eqprobes.jl >> $L 2>&1
  echo "exit $?" >> $L
done
echo "== supereq.jl" >> $L
timeout 600 nice -n 10 $J -t 1 --startup-file=no --project=$LIB $H/prog/supereq.jl >> $L 2>&1
echo "exit $?" >> $L
echo "== basemembers.jl" >> $L
timeout 1500 nice -n 10 $J -t 1 --startup-file=no --project=$LIB $H/basemembers.jl >> $L 2>&1
echo "exit $?" >> $L
grep -E '^(basemembers|probe|supereq|exit|==)' $L
