# source this in a node's job: J, the stage's julia; WORK, a project over the stage's library and the ports' branches
R=/p/projects/coen/julia-trait-bound; PH=$R/wt/prt-exp/implementation/prt
J=${JULIA:-$R/wt/chk4-julia/julia}; WORK=${WORK:-$R/wt/prt-root/work}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/prt-depot:$R/.julia-depot}: JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/prt-tmp
mkdir -p $TMPDIR; ulimit -c 0
head_of() { hostname; date -Is; cat /proc/loadavg; $J -v; for r in prt-tw chk4-julia; do echo "$r $(git -C $R/wt/$r log -1 --format=%h)$(git -C $R/wt/$r diff --quiet HEAD -- . ':!tw-build.log' || echo +edits)"; done; }
