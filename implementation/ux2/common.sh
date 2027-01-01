# ux2 (E-1021): the trees and the setting; everything short-lived is in $U (/p/tmp)
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); I=$H/..; L=$H/logs; R=/p/projects/coen/julia-trait-bound; U=/p/tmp/$USER/tw/ux2; ulimit -c 0
source $R/env.sh > /dev/null 2>&1
ROOT=$R/wt/tjoin-root; JT=${JT:-$R/wt/tjoin-julia}; J=$JT/julia
export JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JULIA_LOAD_PATH="@:@stdlib" TW_ROOT=$ROOT
export JULIA_DEPOT_PATH=$U/depot:$R/.julia-depot:
mkdir -p $TMPDIR $L $U/depot
# a directory of its own for a session: the project with absolute paths, and the data
workdir() { rm -rf $1; mkdir -p $1; sed "s#\"\.\./#\"$ROOT/#" $ROOT/work/Project.toml > $1/Project.toml; sed "s#\"\.\./#\"$ROOT/#" $ROOT/work/Manifest.toml > $1/Manifest.toml; cp $I/ux1/data/*.csv $1/; }
# session <directory> <inputs> <log name> [julia flags]: typed into a real prompt
session() { local w=$1 f=$2 n=$3; shift 3; ( cd $w; python3 $I/sch/prompt.py --log $n.log --tsv $n.tsv ${TRACE:+--trace $n.trace} $f -- $J --startup-file=no --banner=no --history-file=no --project=. ${TRACE:+--trace-compile=$n.trace --trace-compile-timing} "$@" > $n.out 2> $n.err ); }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is)"; echo "julia $(git -C $JT rev-parse --short=10 HEAD) ($($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')), $(for r in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD || echo +dirty) "; done)"; }
