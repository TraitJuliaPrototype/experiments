#!/bin/bash
# One script at 8 seeds side by side:   many.sh <base|fix> <script> <cases>     log: logs/<script>-<build>.log
source "$(dirname "$0")/env.sh"; b=$1; use $b; s=$2; export JULIA_LOAD_PATH="$DEP/pkgs:@stdlib"; O=$H/out/$(basename $s .jl)-$b${TAG:-}; mkdir -p $O; L=$H/logs/$(basename $s .jl)-$b${TAG:-}.log
$J --startup-file=no -e 'using TraitWorld, Random'
for i in 1 2 3 4 5 6 7 8; do timeout ${TL:-1500} $J --startup-file=no $H/prog/$s $i $3 > $O/$i.txt 2>&1 & done; wait
{ head_ $b; grep -h '^COUNT' $O/*.txt; for i in 1 2 3 4 5 6 7 8; do grep -q '^COUNT' $O/$i.txt || echo "NOT FINISHED $i: $(tail -3 $O/$i.txt)"; done; echo; for i in 1 2 3 4 5 6 7 8; do grep -v '^COUNT' $O/$i.txt | head -${SHOW:-40} | cut -c1-500; done; } > $L; grep -E '^(COUNT|NOT)' $L
