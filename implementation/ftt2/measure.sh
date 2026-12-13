#!/bin/bash
# E-591 (FT-T2): warm (the check three times in one session, timed.jl) and cold (the precompile with and without the check,
# gt39.jl, two runs each), TableCore and ODECore, heads (julia-next + TraitWorld) and ftt2 (the stage), ftt2p (the stage, the port following the design), in one job on one
# node, each setting with a depot of its own.      tools-local/onnode.sh -c 4 -t 3:00:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); W=$(cd "$R/../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; export JULIA_PKG_OFFLINE=true
tag=$1
echo "# measure $tag $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | heads $(git -C $W/julia-next log -1 --format=%h) $(git -C $W/TraitWorld log -1 --format=%h) | ftt2 $(git -C $W/wt/ftt2-julia log -1 --format=%h) $(git -C $W/wt/ftt2-tw log -1 --format=%h) port $(git -C $W/wt/ftt2-tde log -1 --format=%h)" > $H/logs/measure-$tag.txt
for st in ${SETTINGS:-heads ftt2 ftt2p}; do
  case $st in heads) J=$W/julia-next/julia; DEP=$W/wt/ftt2-depot-mheads ;; ftt2) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-mftt2 ;; ftt2p) J=$W/wt/ftt2-julia/julia; DEP=$W/wt/ftt2-depot-mftt2p ;; esac
  for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
    IFS=: read lab pkg mod <<< "$l"
    E=$H/env-$lab-$st; [ -d $E ] || continue
    export JULIA_DEPOT_PATH=$DEP:$W/.julia-depot:
    nice -n 10 $J --startup-file=no --project=$E -e "using $pkg" > /dev/null 2>&1
    nice -n 10 $J --startup-file=no --project=$E $H/timed.jl $pkg $mod 3 > $H/logs/warm-$lab-$st-$tag.txt 2>&1
    nice -n 10 $J --startup-file=no --project=$E $H/gt39.jl $pkg $mod $lab-$st > $H/logs/cold-$lab-$st-$tag.txt 2>&1
    echo "$lab $st: $(grep -c '^run' $H/logs/warm-$lab-$st-$tag.txt) warm runs, $(grep -c precompile $H/logs/cold-$lab-$st-$tag.txt) precompiles" | tee -a $H/logs/measure-$tag.txt
  done
done
echo "# load after $(cut -d' ' -f1-3 /proc/loadavg)" >> $H/logs/measure-$tag.txt
