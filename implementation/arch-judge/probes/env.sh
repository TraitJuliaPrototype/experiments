# env.sh: the probes' trees. Writes only to wt/judge-tmp and wt/judge-depot; reads the dossier's depot and project.
P=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/judge-tmp; T=$R/wt/judge-tmp
JN=$R/wt/ends-julia/julia; JV=$R/julia-vanilla/julia; D=$R/wt/judge-exp/implementation/arch/dossier
NEXT_DEPOT=$R/wt/judge-depot/next:$R/wt/arch-depot/dossier-next:$R/.julia-depot:
PLAIN_DEPOT=$R/wt/judge-depot/plain:
WORK=$R/wt/arch-tmp/next/work      # the dossier's project, read only
head_of() { echo "$(hostname), load $(cut -d' ' -f1-3 /proc/loadavg) of $(nproc --all), $(date -Is), julia next $(git -C $R/wt/ends-julia log -1 --format=%h), plain $(git -C $R/julia-vanilla log -1 --format=%h)"; }
