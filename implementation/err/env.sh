# source this in a node's job: J, the stage's julia; the project of ux1's session over the stage's library (LIBROOT)
R=/p/projects/coen/julia-trait-bound; EH=$R/wt/err-exp/implementation/err
J=${JULIA:-$R/wt/err-julia/julia}; WORK=${WORK:-$R/wt/err-root/work}
export JULIA_DEPOT_PATH=${DEPOT:-$R/wt/err-depot-off:$R/.julia-depot} JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/err-tmp
mkdir -p $TMPDIR
head_of() { hostname; date -Is; cat /proc/loadavg; $J -v; for r in err-tw err-julia; do echo "$r $(git -C $R/wt/$r log -1 --format=%h)$(git -C $R/wt/$r diff --quiet HEAD -- . ':!tw-build.log' || echo +edits)"; done; }
