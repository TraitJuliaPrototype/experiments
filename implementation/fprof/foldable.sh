#!/bin/bash
# foldable.sh: foldable.jl on the system image of the plain policy and of facts, joined by signature.   tools-local/onnode.sh -c 4 -m 20G -t 0:15:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export A=stage; source $D/../price/common.sh; T=$(mktemp -d -p $R/wt/firstuse-tmp/fprof)
$J $D/foldable.jl plain $T/plain > $D/logs/foldable-plain.log 2>&1 & $J --compile-by-facts=all $D/foldable.jl facts $T/facts0 /dev/null > $T/first.log 2>&1 & wait
awk -F'\t' 'NR==FNR { p[$3] = $1; next } ($3 in p) { both++; a += p[$3]; b += $1; if (p[$3] == 1 && $1 == 0) { print $3 > "'$T'/want"; by[$2]++; lost++ } if (p[$3] == 0 && $1 == 1) gained++ }
  END { print "in both images " both "; can be evaluated at compile time: plain " a ", facts " b "; lost " lost ", gained " gained + 0; for (m in by) print by[m] "\t" m | "sort -rn | head -60" }' $T/plain $T/facts0 > $D/logs/foldable-lost.log
touch $T/want; { header; $J --compile-by-facts=all $D/foldable.jl facts $T/facts1 $T/want; } > $D/logs/foldable-facts.log 2>&1
