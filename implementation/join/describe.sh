#!/bin/bash
# (arms xj: julia of `keep` with the library of `ends`; xl: the library of `keep` on the julia of `ends`)
# finding 981: Julia's display of a `Vector{ColSummary}` (what `describe` shows) at a prompt, on each build in turn: the library and the ports as
# they were merged with it. logs/describe.log: the inputs' times and the longest compiles; then the medians. A depot per arm.
#     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this> [rounds] [arm…]
H=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; source $R/env.sh > /dev/null 2>&1; ulimit -c 0; I=$H/..
n=${1:-5}; shift; ARMS=${*:-decl rec ends keep drops}; L=$H/logs/${LOG:-describe}.log; : > $L
export JULIA_PKG_OFFLINE=true TMPDIR=$W/join-tmp JULIA_LOAD_PATH="@:@stdlib"
arm() { case $1 in decl) JT=$W/decl-julia TW=$W/whole-base-tw PR=$W/keep-root ;; rec) JT=$W/rec-julia TW=$W/rec-tw PR=$W/keep-root ;; ends) JT=$W/ends-julia TW=$W/ends-tw PR=$W/keep-root ;;
    keep) JT=$W/keep-julia TW=$W/keep-tw PR=$W/keep-root ;; drops) JT=$W/drops-julia TW=$W/keep-tw PR=$W/keep-root ;; xj) JT=$W/keep-julia TW=$W/ends-tw PR=$W/keep-root ;; xl) JT=$W/ends-julia TW=$W/keep-tw PR=$W/keep-root ;; join) JT=$W/join-julia TW=$W/join-tw PR=$W/join-root ;; esac
  JT=${JTREE:-$JT}; RT=$W/join-tmp/arm-$1${TAG:-}; mkdir -p $RT/work; ln -sfn $TW $RT/TraitWorld; for p in TraitTables TraitCSV TraitMakie TraitDifferentialEquations TraitReport; do ln -sfn $PR/$p $RT/$p; done
  cp $PR/work/{Project,Manifest}.toml $R/wt/whole-root/work/*.csv $RT/work/; export JULIA_DEPOT_PATH=$W/join-depot/desc-$1${TAG:-}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}; J="$JT/julia --startup-file=no"; cd $RT/work; }
printf '#-- 1 using\nusing TraitTables, TraitCSV\n#-- 2 read\nt = TraitCSV.read("visit1.csv")\n#-- 3 describe\ndescribe(t)\n#-- 4 again\ndescribe(t)\n' > $TMPDIR/desc-in.jl
for a in $ARMS; do ( arm $a; echo "ARM $a node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), $(readlink $JT/usr/bin/julia || $JT/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)'), TraitWorld $(git -C $TW rev-parse --short HEAD)" >> $L; $J --project=$RT/work -e 'using TraitTables, TraitCSV' > $RT/pre.log 2>&1 ) & done; wait
for i in $(seq $n); do for a in $ARMS; do ( arm $a; rm -f $RT/trace
  python3 -I $I/sch/prompt.py --log $RT/o.txt --tsv $RT/o.tsv $TMPDIR/desc-in.jl -- $J --trace-compile=$RT/trace --trace-compile-timing --banner=no --history-file=no --project=$RT/work > /dev/null 2>&1
  echo "R $a $i describe $(awk -F'\t' '/^3 desc/{print $2 * 1000}' $RT/o.tsv) ms, show $(grep -a "ColSummary, 1}})" $RT/trace | grep "typeof(Base.show)" | head -1 | grep -oE '[0-9.]+ ms') of $(grep -ac 'precompile(' $RT/trace) compiled" >> $L ); done; done
python3 -I - $L <<'P' | tee -a $L
import sys, re, statistics as s, collections
d = collections.defaultdict(list)
for l in open(sys.argv[1]):
    m = re.match(r'R (\S+) \d+ describe ([\d.]+) ms, show ([\d.]+) ms', l)
    if m: d[m[1]].append((float(m[2]), float(m[3])))
for a, v in d.items(): print('S', a, 'describe %.0f ms, its show compiles %.1f ms; medians of %d' % (s.median(x[0] for x in v), s.median(x[1] for x in v), len(v)))
P
