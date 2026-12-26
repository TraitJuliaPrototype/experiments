#!/bin/bash
# part 1: which functions of the runtime REPL's load spends its instructions in: the profile of `using REPL` less that of an empty process, M instructions.   logs/loadprof<-label>.log
#   tools-local/onnode.sh -c 2 -m 16G -t 20:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/loadprof${2:+-$2}.log; for a in $1; do ( export A=$a; source $H/common.sh; echo "== $a"; header; $J -e 'using REPL'
  for p in "0" "using REPL"; do D=$TMPDIR/lp-$a; mkdir -p $D; perf --buildid-dir $D/bid record -q -e instructions:u -c 200000 -o $D/p $J -t1 -e "$p" > /dev/null 2>&1; perf --buildid-dir $D/bid report -i $D/p --stdio --no-children -g none -F period,sym 2>/dev/null | grep -v "^#" | awk 'NF {n = $1; $1 = ""; print n "\t" $0}' > $D/$([ "$p" = 0 ] && echo e || echo r); done
  awk -F'\t' 'NR == FNR {e[$2] = $1; next} {d = ($1 - e[$2]) / 1e6; t += d; s[$2] = d} END {printf "TOTAL\t%.0f\n", t; for (k in s) if (s[k] > 3) printf "%.1f\t%s\n", s[k], k}' $TMPDIR/lp-$a/e $TMPDIR/lp-$a/r | sort -t'	' -k1,1 -rn | head -45 ); done > $L 2>&1; cat $L
