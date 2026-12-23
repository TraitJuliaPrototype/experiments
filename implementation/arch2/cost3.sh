#!/bin/bash
# cost.sh's stage 3 for the two demonstrators alone.   cost3.sh <label> [inst]
cd "$(dirname "$0")"; export SETTING=off; source common.sh; cd $AH; export ROOT=$(cd ../../../.. && pwd); label=$1
E0=$DB/env-demo
on() { ( export SETTING=$1; shift; source ./common.sh; "$@" ); }
{ header
[ -s cost/ODECore.txt ] && [ "$2" != inst ] || on off $J --project=$E0 cost-instances.jl cost/app-ode.jl ODECore cost/ODECore.txt 2>&1 | grep -v '^ \|^┌\|^│\|^└' | cut -c1-500 | tail -n 12
[ -s cost/TableCore.txt ] && [ "$2" != inst ] || APPARGS=$DB/cost/t.csv on off $J --project=$E0 cost-instances.jl cost/app-table.jl TableCore cost/TableCore.txt 2>&1 | grep -v '^ \|^┌\|^│\|^└' | cut -c1-500 | tail -n 12
[ "$2" = inst ] || for a in "closed off" "engine on" "build off"; do set -- $a; ar=$1 st=$2
  on $st $J --project=$E0 cost-members.jl $ar ODECore - cost/app-ode.jl cost/ODECore.txt 2>&1 | grep '^COST\|^ERROR'
  on $st $J --project=$E0 cost-members.jl $ar TableCore - cost/app-table.jl cost/TableCore.txt 2>&1 | grep '^COST\|^ERROR'
done; } > logs/cost3-$label.log 2>&1
