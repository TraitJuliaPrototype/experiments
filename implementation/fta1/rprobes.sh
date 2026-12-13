#!/bin/bash
# FT-A1: the load-cut review's probes R1 to R12 (../ftl-load-review, the runtime's `Traits` stub, no library) on the stage's
# julia, under one move-1 mode (JULIA_MEMBERSHIP_MOVE1: 0 the present walk, 7 the shadow log, 11 the switch), the cut's
# mask at its default (15; under move 1 only its bits 1 and 4 act). Each probe as images and in a session.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -- bash <this> <label> <move1> [julia tree]
H=$(cd "$(dirname "$0")" && pwd); F=$H/../ftl-load-review; label=$1; export JULIA_MEMBERSHIP_MOVE1=$2; T=${3:-wt/fta1-julia}
export JULIA_MEMBERSHIP_SHADOW_LOG=1
L=fta1-$label
bash $F/run.sh $L $T 15 > /dev/null 2>&1; bash $F/run7.sh $L $T 15 > /dev/null 2>&1; bash $F/run8.sh $L $T 15 > /dev/null 2>&1
bash $F/run11.sh $L $T 15 > /dev/null 2>&1; bash $F/run12.sh $L $T 15 > /dev/null 2>&1
mkdir -p $H/logs/rprobes-$label
for f in $F/logs/*-$L.txt; do mv $f $H/logs/rprobes-$label/; done
S=$H/logs/rprobes-$label.txt
echo "# R1-R12 $label move1=$2 julia $T $(git -C /p/projects/coen/julia-trait-bound/$T rev-parse --short=10 HEAD)" > $S
cat $H/logs/rprobes-$label/probes-$L.txt $H/logs/rprobes-$label/probes7-$L.txt $H/logs/rprobes-$label/probes8-$L.txt \
    $H/logs/rprobes-$label/probes11-$L.txt $H/logs/rprobes-$label/probes12-$L.txt | grep -E "^(R[0-9]+|#)" >> $S
echo "## shadow disagreements: $(cat $H/logs/rprobes-$label/*.txt | grep -c '^shadow disagreement')" >> $S
cat $H/logs/rprobes-$label/*.txt | grep '^shadow disagreement' | sort | uniq -c | head -20 >> $S
cat $S
