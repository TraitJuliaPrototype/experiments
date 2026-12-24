#!/bin/bash
# question 6: callfix.jl on the library and on the copy that splats, with and without the change to Julia's compiler
cd "$(dirname "$0")"; for L in chk2-tw chk2r-splat-tw; do ( export LIB=$L; source ./common.sh; $J --project=$LIB -e 'using TraitWorld' >/dev/null 2>&1
 for k in nofix fix; do ( o=logs/callfix-$k-$L.tsv; for i in 1 2 3; do $J --project=$LIB callfix.jl $k $i/3 > $o.$i 2>$o.e$i & done; wait; { header; cat $o.[123]; } > $o; tail -qn 2 $o.e? | cut -c1-200; rm -f $o.[123] $o.e?; awk -F'\t' -v n=$o 'NF>4{k[$4]++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print ""}' $o ) & done; wait ); done
