# source this in a node's job: J, the stage's julia; its root, depot and project
R=/p/projects/coen/julia-trait-bound; S2=$R/wt/sc2-exp/implementation/sc2; I=$R/wt/sc2-exp/implementation
J=${JULIA:-$R/wt/chk4-julia/julia}; ROOT=${ROOT:-$R/wt/sc2-root}; WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/sc2-depot}:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/sc2-tmp
mkdir -p $TMPDIR $S2/logs
head_of() { hostname; date -Is; cat /proc/loadavg; $J -v; for r in chk4-julia sc2-tw sc2-root/TraitTables sc2-root/TraitCSV; do echo "$r $(git -C $R/wt/$r log -1 --format=%h)$(git -C $R/wt/$r diff --quiet HEAD -- . ':!tw-build.log' || echo +edits)"; done; }
