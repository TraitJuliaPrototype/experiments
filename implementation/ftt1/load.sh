#!/bin/bash
# E-584's attribution: the time of `using TraitWorld` (its image loaded) in fresh processes, heads and stage, 4 each,
# after a warm-up that writes the image.   tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/load-$1.txt; echo "# load $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
for st in heads ftt1; do
  case $st in heads) J=$W/julia-next/julia; LIB=$W/TraitWorld; DEP=$W/wt/ftt1-depot-mheads ;; ftt1) J=$W/wt/ftt1-julia/julia; LIB=$W/wt/ftt1-tw; DEP=$W/wt/ftt1-depot-mftt1 ;; esac
  export JULIA_DEPOT_PATH=$DEP:$W/.julia-depot:
  nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for i in 1 2 3 4; do
    echo "$st $(nice -n 10 $J --startup-file=no --project=$LIB -e 't = time(); using TraitWorld; print(round(time() - t, digits = 3), " s; julia ", Base.GIT_VERSION_INFO.commit_short)')" >> $L
  done
  echo "$st base alone $(nice -n 10 $J --startup-file=no -e 't = time(); 1 + 1; print(round(time() - t, digits = 3))') s; startup $( { /usr/bin/time -f %e nice -n 10 $J --startup-file=no -e 'nothing' ; } 2>&1 ) s" >> $L
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
cat $L
