#!/bin/bash
# The pairs of signatures (E-861), 8 seeds side by side:   pairs.sh <base|fix> [cases a seed]
# Output: out/pairs-<build>/<seed>.txt; the counts of all seeds: logs/pairs-<build>.log
source "$(dirname "$0")/env.sh"; use $1; O=$H/out/pairs-$1; mkdir -p $O; rm -f $O/*.txt
for s in 1 2 3 4 5 6 7 8; do JULIA_LOAD_PATH="$DEP/pkgs:@stdlib" $J --startup-file=no $H/prog/pairs.jl $s ${2:-250} > $O/$s.txt 2>&1 & done; wait
{ head_ $1; grep -h '^==' $O/*.txt; cat $O/*.txt | grep '^COUNT' | awk -F'\t' '{c[$2]+=$3} END{for(k in c) printf "%7d  %s\n", c[k], k}' | sort -k2
  echo; echo "== the first differing pairs"; for s in 1 2 3; do sed '/^== seed/,$d' $O/$s.txt | cut -c1-360 | head -40; done; } > $H/logs/pairs-$1.log
