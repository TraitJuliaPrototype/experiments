#!/bin/bash
# m305: the ODE program trimmed on julia-next (built b56b254372, W-194's queue) beside julia m305's: sections and symbols
R=/p/projects/coen/julia-trait-bound; M=$R/wt/m305-exp/implementation/m305
echo "julia-next built $($R/julia-next/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')"
JULIA_TREE=julia-next DEPOT=$R/wt/m305-depot-mbuilds-next NAME=m305-sym-ode-next LOGDIR=$M/logs/build OUTDIR=$R/wt/m305-scratch bash $R/experiments/implementation/w166/build_c.sh ode $R/experiments/implementation/w156/env_demo > /dev/null 2>&1
A=$R/wt/m305-scratch/w166c-m305-sym-ode-next; B=$R/wt/m305-scratch/w166c-m305-sym-ode
size $A $B
nm $A | awk '{print $NF}' | sed 's/_[0-9]*$//' | sort > $R/wt/m305-scratch/syms-next.txt
nm $B | awk '{print $NF}' | sed 's/_[0-9]*$//' | sort > $R/wt/m305-scratch/syms-m305.txt
echo "symbols: next $(wc -l < $R/wt/m305-scratch/syms-next.txt), m305 $(wc -l < $R/wt/m305-scratch/syms-m305.txt), differing names $(diff $R/wt/m305-scratch/syms-next.txt $R/wt/m305-scratch/syms-m305.txt | grep -c '^[<>]')"
diff $R/wt/m305-scratch/syms-next.txt $R/wt/m305-scratch/syms-m305.txt | head -20
