#!/bin/bash
# gates-ports.sh sch: the gates that load the ports, with this stage's, one after another, into logs/gates-sch.log
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch; w=$1
[ $w = base ] && { export TW_ROOT=$R/wt/ux1-root SET=base; TW=$R/wt/sch-root/TraitWorld; } || { export TW_ROOT=$R/wt/sch-root; TW=$R/wt/sch-root/TraitWorld; }
{ hostname; for g in n72 n74 n79 n103 n111; do f=$(ls $H/../gates/${g}_*.jl); PROJ=$TW timeout 1500 $H/j.sh $f > $R/wt/sch-tmp/g-$w-$g.out 2>&1; echo "$g exit $?"; grep -E "Fail|Error|OK$" $R/wt/sch-tmp/g-$w-$g.out | head -8 | cut -c1-220; done; } > $H/logs/gates-$w.log 2>&1; cat $H/logs/gates-$w.log
