#!/bin/bash
# the programs of `engrev` on this stage's trees, unchanged (a directory of links with a `common.sh` of this stage); the processes' tables go to scratch, what they say to one file a run, logs/engrev/<what>-<arm>.tsv:
#   table: the 427 bodies, one operation each; gen: the 922 random groups (the shards of ../engrev/logs/gen-on); override: a second package's method at the calls of a passed one;
#   sigs, with: the calls that the head before asked (A=base: sigs), at this stage's library
#   [A=base] [PRE=<rows declared first>] tools-local/onnode.sh -c 40 -m 200G -t 2:00:00 -- bash <this> table|gen|override …
source "$(dirname "$0")/common.sh"; E=$H; Q=${SLURM_JOB_ID:-0}; O=$S/engrev-$A-$Q; mkdir -p $O/logs $E/logs/engrev
# (a run of an hour on a copy of the library, so that work on it goes on)
LC=$S/lib-engrev-$A-$Q; mkdir -p $LC; cp -r $LIB/. $LC/; LIB=$LC
for f in $(ls $I/engrev); do [ $f = logs ] || [ $f = common.sh ] || ln -sfn $(realpath $I/engrev/$f) $O/$f; done; mkdir -p $S/sole; ln -sfn $(realpath $I/sole/build_of.jl) $S/sole/build_of.jl
cat > $O/common.sh <<X
source $E/common.sh; AH=$O; ENGINE=on; LIB=$LIB; J="\$J ${PRE:+-L $PRE}"
header() { echo "node \$(hostname), \$(date -Is), \$A: julia \$(git -C \$JT rev-parse --short=10 HEAD), TraitWorld \$(git -C \$LIB rev-parse --short HEAD)\$(git -C \$LIB diff --quiet HEAD || echo +dirty)"; }
X
$J --project=$LIB -e 'using TraitWorld'
# (one file of a run's parts, its head first, sorted by the number that begins a line)
keep() { { cat $O/logs/$1/head; cat $O/logs/$1/*.tsv | sort -n; } > $E/logs/engrev/$2-$A.tsv; }
# (override.jl, a process for each of its templates, 327: a method of B's may crash Julia's own code, and the process with it; those are named in crashed-<arm>.txt)
each() { l=$1; shift; mkdir -p $O/logs/$l; export O LC l; (source $O/common.sh; header > $O/logs/$l/head)
  seq 0 399 | xargs -P ${N:-40} -I{} bash -c 'source $O/common.sh; timeout ${TO:-2400} $J --project=$LC -t 1 $O/override.jl {} 400 '"$*"' > $O/logs/$l/{}.tsv 2> $O/logs/$l/{}.err || echo "template {}: $(grep -m1 "signal\|ERROR" $O/logs/$l/{}.err | cut -c1-200)" >> $O/logs/$l/ended'
  sort -V $O/logs/$l/ended > $E/logs/engrev/crashed-$A${2:+-$1}.txt 2> /dev/null; }
for t in ${*:-table gen override}; do echo "== $t"; case $t in
  table) LABEL=run bash $O/table.sh ${N:-40}; keep table-on table ;; gen) TO=${TO:-1800} bash $O/run.sh gen.jl gen ${N:-40} 10000 1000; keep gen gen ;; override) each override-run; keep override-run override ;;
  sigs) LABEL=run bash $O/override.sh ${N:-40} sigs; cp $O/logs/sigs.tsv $E/logs/engrev/sigs-$A.tsv ;; with) cp $E/logs/engrev/sigs-base.tsv $O/logs/sigs.tsv; each override-run-with with $O/logs/sigs.tsv; keep override-run-with with ;; esac; done
rm -rf $LC
