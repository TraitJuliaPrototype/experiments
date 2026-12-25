#!/bin/bash
# the target session (../sc2/sessions/schema.jl without its builds, then a trait and four memberships) at a real prompt (../sch/prompt.py),
# base and stage by turns, N rounds after one that is not counted.   tools-local/onnode.sh -c 4 -m 20G -t 1:00:00 -- session.sh
H=$(cd "$(dirname "$0")" && pwd); N=${N:-5}; L=$H/logs/session.log; T=$H/logs/session.tsv
one() { ( A=$1; source $H/common.sh; [ $1 = base ] && root=$R/wt/ends-base-root || root=$R/wt/ends-root; w=$(mktemp -d -p $TMPDIR ses-XXXX); mkdir -p $w/p; cp $root/work/*.csv $w/p/; cd $w/p
  python3 $H/../sch/prompt.py --log $w/out.txt --tsv $w/out.tsv $H/sessions/target.jl -- $JT/julia --startup-file=no --banner=no --history-file=no --project=$root/work > /dev/null
  awk -v a=$1 -v i=$2 -F'\t' 'NR>1{print i"\t"a"\t"$0}' $w/out.tsv; cp $w/out.txt $TMPDIR/session-last-$1.txt ); }
( for A in base stage; do source $H/common.sh; header; done ) > $L
for a in base stage; do one $a 0 > /dev/null; one $a 0 > /dev/null; done
: > $T; for i in $(seq 1 $N); do o="base stage"; [ $((i % 2)) = 0 ] && o="stage base"; for a in $o; do one $a $i >> $T; done; done
python3 $H/session.py $T >> $L; cat $L
