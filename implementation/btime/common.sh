# btime (E-1030): the trees and the setting; everything short-lived is in $U (/p/tmp)
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); I=$H/..; L=$H/logs; R=/p/projects/coen/julia-trait-bound; U=/p/tmp/$USER/tw/btime; ulimit -c 0
source $R/env.sh > /dev/null 2>&1
ROOT=${ROOT:-$R/wt/btime-root}; JT=${JT:-$R/wt/wrap-julia}; J=$JT/julia; DEP=${DEP:-depot}
export JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JULIA_LOAD_PATH="@:@stdlib" TW_ROOT=$ROOT
export JULIA_DEPOT_PATH=$U/$DEP:$R/.julia-depot:
mkdir -p $TMPDIR $L $U/$DEP
now() { date +%s.%N; }; el() { echo "$(now) $1" | awk '{printf "%.2f", $1-$2}'; }
# a directory of its own for a session: the project with absolute paths, and the data
workdir() { rm -rf $1; mkdir -p $1; sed "s#\"\.\./#\"$ROOT/#" $ROOT/work/Project.toml > $1/Project.toml; sed "s#\"\.\./#\"$ROOT/#" $ROOT/work/Manifest.toml > $1/Manifest.toml; cp $I/ux1/data/*.csv $1/ 2>/dev/null || cp $ROOT/work/*.csv $1/; }
session() { local w=$1 f=$2 n=$3; shift 3; ( cd $w; python3 $I/sch/prompt.py --log $n.log --tsv $n.tsv ${TRACE:+--trace $n.trace} $f -- $J --startup-file=no --banner=no --history-file=no --project=. ${TRACE:+--trace-compile=$n.trace --trace-compile-timing} "$@" > $n.out 2> $n.err ); }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(env -u OMP_NUM_THREADS nproc) cores, $(date -Is)"; echo "julia $(git -C $JT rev-parse --short=10 HEAD) ($($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')), $(for r in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do echo -n "$r $(git -C $ROOT/$r rev-parse --short HEAD)$(git -C $ROOT/$r diff --quiet HEAD || echo +dirty) "; done)"; }
# the object by the build's own command (what make_executable runs): obj <dir with driver.jl> <out.a> [VAR=x ...] -- [julia flags]; PRE: a command before it
SCRIPT=$JT/test/trimming/juliac-buildscript.jl
obj() { local d=$1 o=$2; shift 2; local e=(A=1); while [ $# -gt 0 ] && [ "$1" != -- ]; do e+=("$1"); shift; done; shift
  ${PRE:-} env "${e[@]}" $J -t 1 -J $JT/usr/lib/julia/sys.so --compile-by-facts=no --startup-file=no --history-file=no --project=$d --compiled-modules=strict --output-o $o --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe "$@" $SCRIPT $d/driver.jl --output-exe true > $o.log 2>&1; }
