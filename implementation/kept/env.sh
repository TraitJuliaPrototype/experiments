# source this in a node's job: J, the stage's julia; WORK, a project over the stage's library and the ports' branches
R=/p/projects/coen/julia-trait-bound; KH=$R/wt/keep-exp/implementation/kept
J=${JULIA:-$R/wt/keep-julia/julia}; WORK=${WORK:-$R/wt/keep-root/work}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/keep-depot:$R/.julia-depot}: JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=${STORE:-1} TMPDIR=$R/wt/keep-tmp
mkdir -p $TMPDIR ${JULIA_DEPOT_PATH%%:*}; ulimit -c 0
head_of() { hostname; date -Is; cat /proc/loadavg; $J -v; for r in keep-tw keep-julia; do echo "$r $(git -C $R/wt/$r log -1 --format=%h)$(git -C $R/wt/$r diff --quiet HEAD -- . ':!tw-build.log' || echo +edits)"; done; }
