#!/bin/bash
# FT-T2 probe P5: the package check at ODECore's precompile (JULIA_TW_PACKAGE_CHECK) counts 55 entries not fully typed
# where the session's check_fully_typed(ODECore; own = true) counts 54 on the same source: which entry, and why.
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")/.." && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
L=$H/logs/p5-$1.log; echo "# p5 $1 $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
export JULIA_DEPOT_PATH=$W/wt/ftt2-depot-mftt2:$W/.julia-depot:
J=$W/wt/ftt2-julia/julia; E=$H/env-odecore-ftt2
JULIA_TW_PACKAGE_CHECK=ODECore nice -n 10 $J --startup-file=no --project=$E -e 'Base.compilecache(Base.identify_package("ODECore"))' > $H/logs/p5-$1-precompile.txt 2>&1
nice -n 10 $J --startup-file=no --project=$E -e 'using TraitWorld, ODECore; r = TraitWorld.check_fully_typed(ODECore; own = true); show(stdout, MIME"text/plain"(), r)' > $H/logs/p5-$1-session.txt 2>&1
for f in precompile session; do
  echo "== $f: $(grep -m1 'not fully typed there' $H/logs/p5-$1-$f.txt)" >> $L
  grep -oE "^ *rule [0-9]+: [^(]+\(" $H/logs/p5-$1-$f.txt | sed 's/^ *//' | sort > $H/logs/p5-$1-$f.entries
done
echo "== entries in one, not the other (< precompile, > session):" >> $L
diff $H/logs/p5-$1-precompile.entries $H/logs/p5-$1-session.entries >> $L
grep -n -A12 "VectorContinuousCallback" $H/logs/p5-$1-precompile.txt | head -40 >> $L
