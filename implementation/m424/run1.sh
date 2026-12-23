#!/bin/bash
# m424: the tables, the images, the trimmed program, the diagonal case and the two gates on one tree.   run1.sh <label>   (JT=…)
M=$(cd "$(dirname "$0")" && pwd); l=$1
bash $M/table.sh $l; bash $M/pattern.sh $l; bash $M/images.sh $l > /dev/null; bash $M/trimmed.sh $l > /dev/null
source $M/common.sh; (header; $J $M/diagonal.jl) > $M/logs/diagonal-$l.log 2>&1
(header; $J $M/bodies.jl) > $M/logs/bodies-$l.log 2>&1
(header; $J $M/bits.jl) > $M/logs/bits-$l.log 2>&1
(header; $J $M/fold.jl) > $M/logs/fold-$l.log 2>&1
(header; $J $M/old.jl) > $M/logs/old-$l.log 2>&1
for g in n180_applied_bound_crash n181_applied_bound_variants; do (header; $J $M/../gates/$g.jl) > $M/logs/$g-$l.log 2>&1; done
exit 0
