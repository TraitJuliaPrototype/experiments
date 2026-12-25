#!/bin/bash
# ways.sh: ways.jl under each setting, by turns; and, on the test build with the tuple proxy, the run-time sites that stay in the two programs.
#   tools-local/onnode.sh -c 2 -m 16G -t 40:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/ways.log; F=--compile-by-facts=all; one() { ( export A=$1; source $H/common.sh; TAILS_SEAL=$4 $J $3 $H/ways.jl 2>&1 | sed "s/^/$2\t/" ); }
{ for A in plain stage; do ( export A; source $H/common.sh; header ); done
for i in 1 2 3; do one plain plain "" 0; one stage product "" 0; one stage all $F 0; one stage sealed $F 1; done; cat /proc/loadavg; } > $L
awk -F'\t' '$2 == "WAY" {k = $3; if (!(k in o)) {o[k] = ++n; name[n] = k} v = $4 + 0; if (!((k, $1) in m) || v < m[k, $1]) m[k, $1] = v}
  END {print "SUM least of three processes, ms\tplain\tproduct\tall\tsealed\tall / plain"; for (i = 1; i <= n; i++) {k = name[i]; printf "SUM %s\t%.3f\t%.3f\t%.3f\t%.3f\t%.2f\n", k, m[k, "plain"], m[k, "product"], m[k, "all"], m[k, "sealed"], m[k, "all"] / m[k, "plain"]}}' $L >> $L; grep "^SUM\|ERROR" $L
