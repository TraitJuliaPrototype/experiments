# source this: the stage's julia and library (read only), a depot, a temporary directory and work space of the review's own
R=/p/projects/coen/julia-trait-bound; PH=$R/wt/krv-exp/implementation/kept-review
if [ "${ARM:-stage}" = base ]; then J=$R/wt/rec-julia/julia; TWP=$R/TraitWorld; D=$R/wt/krv-depot/base; else J=$R/wt/keep-julia/julia; TWP=$R/wt/keep-tw; D=$R/wt/krv-depot/${DEPOT_OF:-stage}; fi
[ -n "$JULIA_TREE" ] && { J=$JULIA_TREE/julia; D=$R/wt/krv-depot/$(basename $JULIA_TREE); }; [ -n "$LIBRARY" ] && TWP=$LIBRARY
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=${STORE:-1} TMPDIR=$R/wt/krv-tmp
mkdir -p $D; ulimit -c 0
jl() { timeout ${LIMIT:-900} $J --startup-file=no --project=$TWP "$@"; }
head_of() { hostname; date -Is; cat /proc/loadavg; echo "arm ${ARM:-stage} julia $(git -C $(dirname $J) log -1 --format=%h) library $(git -C $TWP log -1 --format=%h)"; }
