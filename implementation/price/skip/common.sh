# skip (E-993, part D): the settings of ../../drops/common.sh for the test build wt/price-lab (never merged). A=on: code instances that rest on facts are
# not validated at a load; A=off: the same build, they are. The switch is ReinferUtils.SKIP_DEEP, set by `-L`: wt/price-lab/skip-<A>/julia.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-on} P=main JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 TMPDIR=$R/wt/price-tmp/skip; mkdir -p $TMPDIR $H/logs
JT=$R/wt/price-lab/skip-$A; mkdir -p $JT; ROOT=$R/wt/price-root; export ROOT TW_ROOT=$ROOT LIB=$ROOT/TraitWorld; WORK=$ROOT/work
if [ $A = on ]; then F="-L $H/on.jl"; else F=; fi
printf '#!/bin/bash\nexec %s/wt/price-lab/julia %s "$@"\n' $R "$F" > $JT/julia.$$; chmod +x $JT/julia.$$; mv $JT/julia.$$ $JT/julia
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/price-depot/price-lab}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $R/wt/price-lab log -1 --format=%h)$(git -C $R/wt/price-lab diff --quiet HEAD || echo +dirty), validation of deep code: $([ $A = on ] && echo skipped || echo done), TraitWorld $(git -C $LIB log -1 --format=%h)"; }
