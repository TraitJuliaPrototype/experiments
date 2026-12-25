# price (E-993): the trees and the setting.  A=base: julia next, 569d9b62df (wt/join-julia, read only; the logs of builds a6b536ed0e and before: c6ebde54d0, wt/drops-julia); A=stage: wt/price-julia (branch price);
# A=plain: v1.13.2 (julia-vanilla, read only); A=plain+: v1.13.2 with upstream's PR 64004 (wt/price-plain, branch price-plain).
# The library and the ports: wt/price-root (the heads of writeup/state.md §1; before the merge of stage join TraitWorld 5df2936). A depot per tree.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-stage} JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/price-tmp JULIA_SESSION_STORE=0; mkdir -p $TMPDIR $H/logs; IMPL=$(cd $H/.. && pwd)
case $A in base) JT=$R/wt/join-julia ;; stage) JT=$R/wt/price-julia ;; plain) JT=$R/julia-vanilla ;; plain+) JT=$R/wt/price-plain ;; *) JT=$R/wt/$A ;; esac
export ROOT=$R/wt/price-root TW_ROOT=$R/wt/price-root; WORK=$ROOT/work
case $A in
plain*) JULIA_DEPOT_PATH=$R/wt/price-depot/$A:$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot: ;;
base) JULIA_DEPOT_PATH=$R/wt/price-depot/$A-join:$R/.julia-depot: ;;
*) JULIA_DEPOT_PATH=$R/wt/price-depot/$A:$R/.julia-depot: ;;
esac; JULIA_DEPOT_PATH=${DEPOT:+$DEPOT:}$JULIA_DEPOT_PATH; export JULIA_DEPOT_PATH; mkdir -p ${JULIA_DEPOT_PATH%%:*}
J="$JT/julia --startup-file=no"
header() { echo "$(hostname), load $(cut -d' ' -f1-3 /proc/loadavg) of $(nproc --all), $(date -Is), $A: julia $(git -C $JT log -1 --format=%h)$(git -C $JT diff --quiet HEAD || echo +dirty)"; }
