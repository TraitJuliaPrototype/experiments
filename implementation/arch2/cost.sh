#!/bin/bash
# What each check costs a package (one after another on one node):
#     tools-local/onnode.sh -c 4 -m 30G -t 2:00:00 -- bash wt/arch2-exp/implementation/arch2/cost.sh <label>
cd "$(dirname "$0")"; export SETTING=off; source common.sh; cd $AH; export ROOT=$(cd ../../../.. && pwd); label=$1
E0=$DB/env-demo; python3 -I ../b5/env.py ../w156/env_demo $LIB $E0 $ROOT
on() { ( export SETTING=$1; shift; source ./common.sh; "$@" ); }
{ header; echo "sources $(git rev-parse --short HEAD); TraitDifferentialEquations $(git -C $ROOT/TraitDifferentialEquations log -1 --format=%h), TraitTables $(git -C $ROOT/TraitTables log -1 --format=%h)"
# 1. a package's precompile: without a check, with the present one (setting off), with the engine (setting on)
for r in 1 2 3; do for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do for s in off on; do
  IFS=: read lab pkg mod <<< "$l"; E=$DB/env-$lab; mkdir -p $E; cp ../ft4/env-$lab/Project.toml $E/; sed "s|/[^\"]*/wt/ft1-tw|$LIB|" ../ft4/env-$lab/Manifest.toml > $E/Manifest.toml
  GT39_SEQ="false true" on $s $J --project=$E ../fts3/gt39.jl $pkg $mod $s-$lab 2>&1 | grep '^precompile\|rror' | sed "s/^precompile/PRE $r $mod setting $s/" | cut -c1-260
done; done; done
# 2. the ports' trait layers, loaded in a session
for r in 1 2 3; do for p in containers toml stats; do for a in "plain off" "check off" "check on"; do set -- $a; SETTING=$2 on $2 $J --project=$LIB cost-load.jl $1 $p 2>&1 | grep '^LOAD\|rror'; done; done; done
# 3. the check at the members: the demonstrators' at what their program uses, the ports' at what their tests use
on off $J --project=$E0 cost-instances.jl cost/app-ode.jl ODECore cost/ODECore.txt 2>&1 | tail -n 3
on off $J --project=$E0 cost-instances.jl cost/app-table.jl TableCore cost/TableCore.txt 2>&1 | tail -n 3
for a in "closed off" "engine on" "build off"; do set -- $a; ar=$1 st=$2
  on $st $J --project=$E0 cost-members.jl $ar ODECore - cost/app-ode.jl cost/ODECore.txt 2>&1 | grep '^COST\|^ERROR'
  on $st $J --project=$E0 cost-members.jl $ar TableCore - cost/app-table.jl cost/TableCore.txt 2>&1 | grep '^COST\|^ERROR'
  on $st $J --project=$LIB cost-members.jl $ar containers ../tier.jl,trait.jl,plain.jl TraitCounters,TraitHeaps containers/instances-end.txt 2>&1 | grep '^COST\|^ERROR'
  on $st $J --project=$LIB cost-members.jl $ar toml ../tier.jl,trait.jl,plain.jl TraitTOMLValue,TraitTOML,TOMLPrinter toml/instances-end.txt 2>&1 | grep '^COST\|^ERROR'
  on $st $J --project=$LIB cost-members.jl $ar stats ../tier.jl,trait.jl,plain.jl TraitDatum,TraitStatistics stats/instances-r7.txt 2>&1 | grep '^COST\|^ERROR'
done; } > logs/cost-$label.log 2>&1
