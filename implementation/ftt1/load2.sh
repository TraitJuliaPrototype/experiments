#!/bin/bash
# E-584's attribution, second step: `using TraitWorld` with the stage's Julia and the heads' library (and the reverse is
# not possible: the stage's library needs Base's `ConvertsTo`), 4 fresh processes after a warm-up.
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/load-$1.txt; echo "# load2 $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg): julia ftt1, TraitWorld heads (fcb56af)" > $L
J=$W/wt/ftt1-julia/julia; LIB=$W/TraitWorld; export JULIA_DEPOT_PATH=$W/wt/ftt1-depot-xjulia:$W/.julia-depot:
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for i in 1 2 3 4; do echo "ftt1 julia + heads library $(nice -n 10 $J --startup-file=no --project=$LIB -e 't = time(); using TraitWorld; print(round(time() - t, digits = 3), " s")')" >> $L; done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $L; cat $L
