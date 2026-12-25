# (RV: the prefix of the directories it writes, below wt/)
# source this: the stage's julia and library (read only), a depot, a temporary directory and work space of the review's own
R=/p/projects/coen/julia-trait-bound; PH=$(cd $(dirname ${BASH_SOURCE[0]}) && pwd); KRV=$R/wt/${RV:-krv}
if [ "${ARM:-stage}" = base ]; then J=$R/wt/ends-julia/julia; TWP=$R/TraitWorld; D=$KRV-depot/base; else J=$R/wt/keep-julia/julia; TWP=$R/wt/keep-tw; D=$KRV-depot/${DEPOT_OF:-stage}; fi
[ -n "$JULIA_TREE" ] && { J=$JULIA_TREE/julia; D=$KRV-depot/$(basename $JULIA_TREE); }; [ -n "$LIBRARY" ] && TWP=$LIBRARY
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=${STORE:-1} TMPDIR=$KRV-tmp
mkdir -p $D; ulimit -c 0
jl() { timeout ${LIMIT:-900} $J --startup-file=no --project=$TWP "$@"; }
head_of() { hostname; date -Is; cat /proc/loadavg; echo "arm ${ARM:-stage} julia $(git -C $(dirname $J) log -1 --format=%h) library $(git -C $TWP log -1 --format=%h)"; }
