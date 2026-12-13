#!/bin/bash
# FT-A1 review: run a probe under move 1's modes, each argument set in a fresh process, on a compute node:
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <label> <probe.jl> impl|tw [args, ...]
# impl: the project experiments/implementation (the package `Traits`, the image probes' packages on LOAD_PATH);
# tw: TraitWorld fta1 (wt/fta1-tw). MASKS: the values of JULIA_MEMBERSHIP_MOVE1 to run (default "11 0"; 11 the stage's
# default, 7 the present walk in full on the could-join state, 0 the present mechanism). JT: the julia tree.
# Each further argument is one run's ARGS, split at spaces.
H=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
JT=${JT:-wt/fta1-julia}; J=$R/$JT/julia
label=$1; P=$2; proj=$3; shift 3
case $proj in impl) PR=$(cd $H/.. && pwd) ;; tw) PR=$R/wt/fta1-tw ;; esac
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/fta1-review-depot}:$R/wt/fta1-depot:$R/.julia-depot:
mkdir -p $H/logs; L=$H/logs/$(basename $P .jl)-$label.log
echo "# $(basename $P) $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT $(git -C $R/$JT log -1 --format=%h) TraitWorld $(git -C $R/wt/fta1-tw log -1 --format=%h) masks ${MASKS:-11 0}" > $L
# the images written once, under the build's default
if [ "$proj" = impl ]; then
  nice $J --startup-file=no --project=$PR -e 'push!(LOAD_PATH, ARGS[1]); using Traits; for p in readdir(ARGS[1]); Base.require(Main, Symbol(p)); end' $H/probes/pkgs >> $L 2>&1
else
  nice $J --startup-file=no --project=$PR -e 'using TraitWorld' >> $L 2>&1
fi
[ $# = 0 ] && set -- ""
for m in ${MASKS:-11 0}; do
  for a in "$@"; do
    echo "=== move1=$m run: $a" >> $L
    JULIA_MEMBERSHIP_MOVE1=$m nice $J --startup-file=no --project=$PR $H/probes/$P $a >> $L 2>&1
    echo "exit $?" >> $L
  done
done
grep -E '^(Q[0-9]|=== |exit [1-9])' $L
