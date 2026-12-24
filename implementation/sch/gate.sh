#!/bin/bash
# gate.sh: gate n264 with this stage's ports, into logs/n264.log
R=/p/projects/coen/julia-trait-bound; H=$R/wt/sch-exp/implementation/sch
export TW_ROOT=$R/wt/sch-root; { hostname; PROJ=$R/wt/sch-root/TraitWorld $H/j.sh $H/../gates/n264_a_table_carries_its_schema.jl; echo "exit $?"; } > $H/logs/n264.log 2>&1; cat $H/logs/n264.log
