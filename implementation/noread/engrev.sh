#!/bin/bash
# the programs of `engrev` on this stage's trees, unchanged (a directory of links with a `common.sh` of this stage), logs in logs/engrev<-own for A=own>/:
#   table: the 427 bodies, one operation each; gen: the 922 random groups (the shards of ../engrev/logs/gen-on); override: a second package's method at the calls of a passed one;
#   sigs, with: the calls that the head before asked (A=own: sigs), at this stage's library
#   [A=own] [PRE=<rows declared first>] tools-local/onnode.sh -c 40 -m 200G -t 2:00:00 -- bash <this> table|gen|override …
source "$(dirname "$0")/common.sh"; E=$H; O=$S/engrev-$A; mkdir -p $O; L=$E/logs/engrev$([ $A = own ] && echo -own); mkdir -p $L
# (a run of an hour on a copy of the library, so that work on it goes on)
[ $A = own ] || { rm -rf $S/lib-engrev; mkdir $S/lib-engrev; cp -r $LIB/. $S/lib-engrev/; LIB=$S/lib-engrev; }
for f in $(ls $I/engrev); do [ $f = logs ] || [ $f = common.sh ] || ln -sfn $(realpath $I/engrev/$f) $O/$f; done; mkdir -p $S/sole; ln -sfn $(realpath $I/sole/build_of.jl) $S/sole/build_of.jl; ln -sfn $L $O/logs
cat > $O/common.sh <<X
source $E/common.sh; AH=$O; ENGINE=on; LIB=$LIB; J="\$J ${PRE:+-L $PRE}"
header() { echo "node \$(hostname), \$(date -Is), \$A: julia \$(git -C \$JT rev-parse --short=10 HEAD), TraitWorld \$(git -C \$LIB rev-parse --short HEAD)\$(git -C \$LIB diff --quiet HEAD || echo +dirty)"; }
X
$J --project=$LIB -e 'using TraitWorld'
for t in ${*:-table gen override}; do echo "== $t"; case $t in
  table) LABEL=run bash $O/table.sh ${N:-40} ;; gen) TO=${TO:-900} bash $O/run.sh gen.jl gen ${N:-40} 10000 1000 ;; override) LABEL=run bash $O/override.sh ${N:-40} ;;
  sigs) LABEL=run bash $O/override.sh ${N:-40} sigs ;; with) cp $E/logs/engrev-own/sigs.tsv $L/; LABEL=run bash $O/override.sh ${N:-40} with ;; esac; done
