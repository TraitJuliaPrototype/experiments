#!/bin/bash
# FT-T2 (E-592, E-589's setting): `using TraitWorld` (its image written) in fresh processes, 4 each, and the ODE port's load
# (../w145/loads/load.jl, 2 each), the heads against the stage.    tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/load-$1.txt; echo "# load $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg); threads $JULIA_NUM_THREADS" > $L
for st in heads ftt2; do
  case $st in heads) J=$W/julia-next/julia; LIB=$W/TraitWorld; DEP=$W/wt/ftt2-depot-mheads; E=$H/env-odecore-heads ;; ftt2) J=$W/wt/ftt2-julia/julia; LIB=$W/wt/ftt2-tw; DEP=$W/wt/ftt2-depot-mftt2; E=$H/env-odecore-ftt2 ;; esac
  export JULIA_DEPOT_PATH=$DEP:$W/.julia-depot:
  nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  nice -n 10 $J --startup-file=no --project=$E -e 'using ODECore' > /dev/null 2>&1
  for i in 1 2 3 4; do
    echo "$st library $(nice -n 10 $J --startup-file=no --project=$LIB -e 't = time(); using TraitWorld; print(round(time() - t, digits = 3), " s; julia ", Base.GIT_VERSION_INFO.commit_short)')" >> $L
  done
  for i in 1 2; do
    echo "$st ODECore $(nice -n 10 $J --startup-file=no --project=$E -e 't = time(); using ODECore; print(round(time() - t, digits = 3), " s")')" >> $L
  done
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
