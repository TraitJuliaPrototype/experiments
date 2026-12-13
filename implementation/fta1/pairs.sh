#!/bin/bash
# FT-A1 part 1 (E-593): what the rule on pairs refuses (traits §12.1). The pair log (JULIA_TW_PAIR_LOG) over the library's
# test files (each in a session), and over the precompiles and loads of the library, the demonstrators (env-demo), the
# forks (env-forks) and NetworkDynamics (env-nd), in a fresh depot so that every package's declarations run.
#     tools-local/onnode.sh -c 8 -t 2:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia; LIB=$R/${LIB:-wt/fta1-tw}
DEP=$R/wt/fta1-depot-pairs-$label; rm -rf $DEP; mkdir -p $DEP
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot:
P=$H/logs/pairs-$label.txt; L=$H/logs/pairs-$label.log; : > $P
export JULIA_TW_PAIR_LOG=$P
echo "# pairs $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty) TDE $(git -C $R/wt/fta1-tde log -1 --format=%h) forks $(git -C $R/forks log -1 --format=%h) ndport $(git -C $R/ndport log -1 --format=%h)" > $L
step() { local n=$1; shift; local b=$(wc -l < $P); echo "## $n" >> $L; nice -n 10 "$@" >> $L 2>&1; echo "## $n: exit $?, pairs logged $(( $(wc -l < $P) - b ))" >> $L; }
step library-tests $J --startup-file=no --project=$LIB $R/experiments/implementation/ft3/libtests.jl $LIB
step demonstrators $J --startup-file=no --project=$H/env-demo -e 'using TraitWorld, TraitDifferentialEquations, TraitCSV, TraitTables, TraitMakie, PlainTables'
step forks $J --startup-file=no --project=$H/env-forks -e 'using TraitWorld, CSV, DataFrames, Tables'
step networkdynamics $J --startup-file=no --project=$H/env-nd -e 'using NetworkDynamics'
echo "# by kind: $(cut -f1 $P | sort | uniq -c | tr '\n' ' ')" >> $L
grep -E '^(#|## .*exit)' $L; echo "---"; cut -c1-300 $P | sort | uniq -c | sort -rn | head -40
