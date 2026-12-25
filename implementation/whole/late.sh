#!/bin/bash
# criterion 4: the packages in several orders, then later packages (probes/late.jl), base and stage; logs/late-<engine>.log
#     [ENGINE=on] tools-local/onnode.sh -c 12 -m 80G -t 40:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export ENGINE=${ENGINE:-off}; T="TraitTables TraitCSV TraitMakie"
arm() { export STAGE=$1; source $D/common.sh; export JULIA_LOAD_PATH="@:$([ $ENGINE = on ] && echo $I/ne8b/prefs-on:)$AH/probes:$W/comp-work/env-real:@stdlib" ORDER=; o=$TMPDIR/late-$ARM; mkdir -p $o; }
for a in base stage; do ( arm $a; $J --project=$WORK -e 'using TraitTables, TraitCSV, TraitMakie, InlineStrings, OffsetArrays, LateCell, LatePlot; println(sum(LateCell.total(Doses([1.0, 2.0]))))' > $o/pre 2>&1 ) & done; wait
run() { a=$1; n=$2; arm $a; export ORDER="$3"; shift 3; export TRACE=$o/trace-$n; rm -f $TRACE; { echo "== $a $n: $ORDER | $*"; $J --project=$WORK --trace-compile=$TRACE $D/probes/late.jl $* 2>&1; } > $o/r-$n; }
for a in base stage; do n=0
  while IFS='|' read -r ord late; do n=$((n+1)); run $a $n "$ord" $late & while [ $(jobs -r | wc -l) -ge 10 ]; do wait -n; done; done <<X
$T|InlineStrings
$T|OffsetArrays
$T|LateCell
$T|LatePlot
$T|InlineStrings OffsetArrays LateCell LatePlot
$T|LatePlot LateCell OffsetArrays InlineStrings
TraitMakie TraitCSV TraitTables|LateCell LatePlot InlineStrings
InlineStrings OffsetArrays $T|LateCell LatePlot
LateCell $T|LatePlot OffsetArrays
LatePlot $T|LateCell InlineStrings
X
done; wait
{ for a in base stage; do arm $a; header; cut -c1-300 $o/pre | tail -12; for n in $(seq 10); do cat $o/r-$n; done; done; } > $D/logs/late-$ENGINE.log; grep "^==\|^LOADED\|^LATE\|ERROR" $D/logs/late-$ENGINE.log | cut -c1-260
