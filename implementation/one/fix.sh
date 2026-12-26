#!/bin/bash
# Point 3: the fixes tried in a copy of the root (/p/tmp/$USER/tw/one/fixroot), then the counts again: logs/fix/.   -c 16 -m 110G -t 1:00:00
#   fix_ports.py states what changes; logs/fix/ports.diff is it.
A=$(cd "$(dirname "$0")" && pwd); O=/p/tmp/$USER/tw/one; F=$O/fixroot
rm -rf $F; cp -a $O/root $F; python3 -I $A/fix_ports.py $F; mkdir -p $A/logs/fix
for r in TraitTables TraitDifferentialEquations; do diff -ru $O/root/$r $F/$r | sed "s|$O/||"; done > $A/logs/fix/ports.diff
export ROOT=$F DSET=fix LG=$A/logs/fix
source $A/common.sh; JULIA_NUM_PRECOMPILE_TASKS=12 $J --project=$ROOT/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $LG/pre.log 2>&1
bash $A/calls.sh TableCore ODECore; APPS="table ode" bash $A/prog.sh
