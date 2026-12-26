# source this: stage memr (E-1006). The tools are those of ../mem and ../mem/review; the build, the library, the depot and the temporary directory are this stage's.
# SIDE=memr (default) | sites (julia 52cd2771f3, read only) | cyclemem (julia c45688476e, read only) | turn (julia a15ed941b3, stage turn, read only) | memrb (part B, while the oracles run on part A)
R=/p/projects/coen/julia-trait-bound; ME=$R/wt/memr-exp/implementation/memr; M=$ME/../mem
case ${SIDE:=memr} in turn2) export JULIA_TREE=$R/wt/memr-julia LIBRARY=$R/wt/memr-tw;; memr) export JULIA_TREE=$R/wt/memr-julia LIBRARY=$R/wt/memr-tw;; cyclemem) export JULIA_TREE=$R/wt/cycle-julia LIBRARY=$R/wt/cycle-tw;; sites) export JULIA_TREE=$R/wt/sites-julia LIBRARY=$R/wt/memr-tw;; turn) export JULIA_TREE=$R/wt/turn-julia LIBRARY=$R/wt/memr-tw;; memrb) export JULIA_TREE=$R/wt/memr-juliab LIBRARY=$R/wt/memr-tw;; esac
export MEM_DB=$R/wt/memr-depot-demo; export SIDE MEM_HERE=$M MEM_TMP=$R/wt/memr-tmp/$SIDE MEM_WORK=$R/wt/memr-work DEPOT=${DEPOT:-$R/wt/memr-depot-$SIDE} MEM=built KEPT=$ME/../kept-review ROOT=$R/wt/memr-root
source $M/env.sh
