#!/bin/bash
# campaign.sh <label> [arm ...] : every build of the question, on one node, 3 timed runs each, one sampled and one dumped; the images first.
#     tools-local/onnode.sh -c 34 -m 200G -t 2:00:00 -- bash <this> <label>
# Arms: <tree>:<program>. Logs in ../logs/p2-<label>/ (results.txt, *.phases; *.owners from owners.py; the listings stay in wt/ftb-p2/runs).
set -eu; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); l=$1; shift; O=$R/wt/ftb-p2/runs-$l; L=$H/../logs/p2-$l; mkdir -p $O $L; J=${JT:-wt/ftb-julia2}; V=julia-vanilla
python3 $H/gen.py $R/wt/ftb-p2 1 4 16
ARMS=${@:-$V:hello0 $J:hello0 $J:hello $J:prog1 $J:prog4 $J:prog16 $J:own1 $J:own4 $J:own16 $V:plain1 $V:plain4 $V:plain16 $J:plain1 $J:plain4 $J:plain16 $J:table $J:ode}
export DEMO=$R/wt/ftb-root/experiments/implementation/w156/env_demo
set_() { local n=${2//[a-z]/}; A=$R/wt/ftb-p2/$2.jl; export ENVP=$R/wt/ftb-p2/env; case $2 in hello0|hello) A=$R/experiments/implementation/w135/apps/hello.jl; ENVP=$DEMO; P=; [ $2 = hello ] && P=TraitWorld || true;;
  prog*|own*) P="TraitWorld FTP$n";; plain*) P=PTP$n; [ $1 != $V ] || ENVP=$R/wt/ftb-p2/env-vanilla;; table) A=$R/experiments/implementation/w135/apps/table.jl; ENVP=$DEMO; P="TraitWorld TraitCSV TraitTables";;
  ode) A=$R/experiments/implementation/w135/apps/ode.jl; ENVP=$DEMO; P="TraitWorld TraitDifferentialEquations";; esac; [ $2 != hello0 ] || { mkdir -p $O; cp $A $O/hello0.jl; A=$O/hello0.jl; }; }
echo "# $l $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | $J $(git -C $J log -1 --format=%h) $V $(git -C $V log -1 --format=%h) TraitWorld $(git -C wt/ftb-tw log -1 --format=%h) | one image thread" | tee -a $O/results.txt
export JULIA_PKG_OFFLINE=true
JULIA_DEPOT_PATH=$R/wt/ftb-depot-p2-$(basename $V):$R/.julia-depot: $R/$V/julia --startup-file=no --project=$R/wt/ftb-p2/env-vanilla -e 'using Pkg; Pkg.develop([PackageSpec(path=p) for p in ARGS])' $R/wt/ftb-p2/PTP{1,4,16} > $O/env.log 2>&1
for a in $ARMS; do set_ ${a%%:*} ${a##*:}; [ -z "$P" ] || JULIA_DEPOT_PATH=$R/wt/ftb-depot-p2-$(basename ${a%%:*}):$R/.julia-depot: $R/${a%%:*}/julia -t1 --startup-file=no --project=$ENVP -J $R/${a%%:*}/usr/lib/julia/sys.so -e 'Base.Precompilation.precompilepkgs(String.(ARGS))' $P > $O/pre.log 2>&1 || { tail -20 $O/pre.log; exit 1; }; done
echo "# images written; load $(cut -d' ' -f1-3 /proc/loadavg)" | tee -a $O/results.txt
for k in "timed 1" "timed 2" "timed 3" "perf 1" "dump 1"; do set -- $k; for a in $ARMS; do
  while [ $(jobs -r | wc -l) -ge ${JOBS:-30} ]; do sleep 0.2; done
  set_ ${a%%:*} ${a##*:}; bash $H/one.sh $O ${a%%:*} $A "$P" $1 $2 > /dev/null 2>&1 & done; done; wait
echo "# end; load $(cut -d' ' -f1-3 /proc/loadavg)" >> $O/results.txt
for f in $O/*-dump-1.tsv; do b=$(basename $f -dump-1.tsv); x=; case $b in *-prog*) x=$O/${b/prog/own}-dump-1.tsv;; esac; python3 $H/owners.py $f ${f%.tsv}.nm $x > $L/$b.owners; done
cp $O/results.txt $O/*.phases $L/; sort $L/results.txt
