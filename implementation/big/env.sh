# env.sh (E-992): the trees of the bigger-picture review. ARM=next (julia 580bb7066a in wt/keep-julia, the library and ports of wt/keep-root)
# or plain (v1.13.2 in julia-vanilla, upstream's packages of E-971). Reads others' depots behind its own; writes only wt/big-depot and wt/big-tmp.
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/big-tmp JULIA_SESSION_STORE=0; ARM=${ARM:-next}; mkdir -p $R/wt/big-depot/$ARM $R/wt/big-tmp/$ARM
case $ARM in
next) JT=$R/wt/keep-julia; W=$R/wt/keep-root/work; export JULIA_DEPOT_PATH=$R/wt/big-depot/next:$R/wt/keep-tmp/loads-j:$R/.julia-depot:;;
plain) JT=$R/julia-vanilla; W=$R/wt/big-tmp/plain/work; mkdir -p $W; [ -e $W/Manifest.toml ] || cp $R/wt/ux1-root/work-plain/*.toml $W/
  export JULIA_DEPOT_PATH=$R/wt/big-depot/plain:$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:;;
esac
J="$JT/julia --startup-file=no --project=$W"
head_of() { echo "$(hostname), load $(cut -d' ' -f1-3 /proc/loadavg) of $(nproc --all), $(date -Is), $ARM: julia $(git -C $JT log -1 --format=%h)"; }
