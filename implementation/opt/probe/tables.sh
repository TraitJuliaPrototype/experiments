#!/bin/bash
# tables.jl before this stage and with it, by turns, three processes of each       tools-local/onnode.sh -c 2 -m 40G -t 1:00:00 -- <this>       logs/tables.log
H=$(cd "$(dirname "$0")" && pwd); source $H/common.sh
{ header; for i in 1 2 3; do UNION=1 bash $H/ref.sh $H/tables.jl | sed "s/^TABLE/before/"; bash $H/j.sh $H/tables.jl | sed "s/^TABLE/opt/"; done | grep "^before\|^opt" > $U/tables
awk -F'\t' '{split($3, a, " "); k = $2 FS $1; if (!(k in m) || a[1] + 0 < m[k]) m[k] = a[1] + 0; b[k] = $4; if (!($2 in s)) {s[$2]; o[++n] = $2}} END {print "step\tbefore ms\topt ms\tbefore\topt"; for (i = 1; i <= n; i++) print o[i] "\t" m[o[i] FS "before"] "\t" m[o[i] FS "opt"] "\t" b[o[i] FS "before"] "\t" b[o[i] FS "opt"]}' $U/tables; header; } > $L/tables.log 2>&1
