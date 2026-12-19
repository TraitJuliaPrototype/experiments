#!/bin/bash
# m305: build the ODE program trimmed on julia m305 and count the binary's symbols from the compiler's inference
R=/p/projects/coen/julia-trait-bound; M=$R/wt/m305-exp/implementation/m305
JULIA_TREE=wt/m305-julia DEPOT=$R/wt/m305-depot-mbuilds NAME=m305-sym-ode LOGDIR=$M/logs/build OUTDIR=$R/wt/m305-scratch bash $R/experiments/implementation/w166/build_c.sh ode $R/experiments/implementation/w156/env_demo > /dev/null 2>&1
B=$R/wt/m305-scratch/w166c-m305-sym-ode
ls -la $B
echo "symbols: $(nm $B 2>/dev/null | wc -l)"
echo "with abstract_call: $(nm $B 2>/dev/null | grep -c 'abstract_call')"
echo "with typeinf: $(nm $B 2>/dev/null | grep -c 'typeinf')"
echo "with MemberLeft or member_check_answer: $(nm $B 2>/dev/null | grep -cE 'MemberLeft|member_check_answer|member_left')"
nm $B 2>/dev/null | grep -E 'abstract_call_gf_by_type|member_check' | head -5
