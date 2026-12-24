R=/p/projects/coen/julia-trait-bound
for l in prt-tw sc2-tw prt-tw sc2-tw; do ( export LIB=$R/wt/$l JT=$R/wt/chk4-julia LOGS=$R/wt/sc2-tmp/q-$l; mkdir -p $LOGS; source $R/wt/sc2-exp/implementation/comp/common.sh; arm typed; $J --project=$PROJ -e "using Lab" >/dev/null 2>&1
 QUIET=1 $J --project=$PROJ --trace-compile=$LOGS/trace --trace-compile-timing $H/ttfx.jl 2>/dev/null | sed "s/^/$l /"; ) ; done
