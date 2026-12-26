# source this: E-989 part 1. The builds are read only: julia `next` (wt/ends-julia), TraitWorld `unified`; the depot, the temporary directory and the work space are this stage's
R=/p/projects/coen/julia-trait-bound; H=${MEM_HERE:-$R/wt/mem-exp/implementation/mem}; W=${MEM_WORK:-$R/wt/mem-work}
T=${JULIA_TREE:-$R/wt/ends-julia}; J=$T/julia; TWP=${LIBRARY:-$R/TraitWorld}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/mem-depot/$(basename $T)}:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0 JULIA_NUM_THREADS=1 TMPDIR=${MEM_TMP:-$R/wt/mem-tmp}
export MEM_TREE=$T
# the build's driver: the tree's own, or the trial's
driver_of() { [ -n "${MEM_DRIVER:-}" ] && { echo $MEM_DRIVER; return; }; [ "${MEM:-}" = built ] && echo $T/test/trimming || echo $H/driver; }
mkdir -p ${JULIA_DEPOT_PATH%%:*} $TMPDIR $W $H/logs; ulimit -c 0
head_of() { echo "$(hostname) $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $T log -1 --format=%h) TraitWorld $(git -C $TWP log -1 --format=%h) TraitCSV $(git -C ${ROOT:-$R}/TraitCSV log -1 --format=%h) TraitTables $(git -C ${ROOT:-$R}/TraitTables log -1 --format=%h) TraitMakie $(git -C ${ROOT:-$R}/TraitMakie log -1 --format=%h) TraitDifferentialEquations $(git -C ${ROOT:-$R}/TraitDifferentialEquations log -1 --format=%h) | mem $(git -C $H log -1 --format=%h)$(git -C $H diff --quiet HEAD -- . ':!logs' || echo +edits) MEM=${MEM:-}"; }
# a mode's name: base|union|pre|all|live, with +nm where the round "no member is a fact" is made only if the last round met a split with no member,
# with +places where the places that no reading has today are read too (README §3)
mode_of() { [ $1 = built ] && { export MEM=built; return; }; export MEM=${1%%+*} MEM_NM=0 MEM_PLACES=0; case $1 in *+nm*) export MEM_NM=1;; esac; case $1 in *+places*) export MEM_PLACES=1;; esac; }
