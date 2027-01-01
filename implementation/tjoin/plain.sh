#!/bin/bash
# probes/plain.jl and fprof's joins.jl on v1.13.2 and the arms: the files must be equal.  tools-local/onnode.sh -c 8 -m 40G -t 0:40:00 -- bash <this> [arm …]     logs/plain.log
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/plain.log; A=plain; source $H/common.sh; T=$(mktemp -d -p $TMPDIR)
for a in plain ${@:-base tjoin}; do ( A=$a; source $H/common.sh; $J -e 'for m in (Core, Base), n in names(m); isdefined(m, n) || continue; t = getglobal(m, n); t isa Type && println(t); end' | sort -u > $T/n-$a ); done
cp $T/n-plain $T/n; for a in ${@:-base tjoin}; do comm -12 $T/n $T/n-$a > $T/m; mv $T/m $T/n; done; header > $L
for a in plain ${@:-base tjoin}; do ( A=$a; source $H/common.sh; { header; $J $H/probes/plain.jl $T/a-$a $T/n; $J $H/../fprof/joins.jl $T/b-$a; } > $T/l-$a 2>&1 ) & done; wait
{ for a in plain ${@:-base tjoin}; do cat $T/l-$a; for x in a b; do if cmp -s $T/$x-plain $T/$x-$a; then echo "   $x: equal to v1.13.2's ($(wc -l < $T/$x-$a) lines)"; else echo "   $x: DIFFERS from v1.13.2's in $(diff $T/$x-plain $T/$x-$a | grep -c '^>') lines"; diff $T/$x-plain $T/$x-$a | head -12 | cut -c1-240; fi; done; done; } >> $L; rm -rf $T; cat $L
