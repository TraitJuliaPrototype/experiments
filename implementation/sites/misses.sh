#!/bin/bash
# part 2: the dynamic calls that the call site's cache does not answer, by callee (site/leaf/assoc/full), under `all`; the runtime's dispatch profiler counts the whole process, compile time too.   logs/misses.log
#   A=<arm> tools-local/onnode.sh -c 6 -m 40G -t 40:00 -- bash <this>
source "$(dirname "$0")/common.sh"; upstream; export JULIA_LOAD_PATH="@:$I/mixed:@stdlib" JULIA_DISPATCH_PROFILE=1; T=$(mktemp -d); sed '/^const RT/,$d' $I/cycle/probes/ode.jl > $T/ode.jl; F=${F---compile-by-facts=all}
p() { n=$1; shift; { echo "== $n"; $J -t1 $F --project=$UP "$@" 2>&1 | sed -n '/by callee method/,/by call site/p' | awk -F'   ' '/\//{ split($NF, c, "/"); t += $1; site += c[1]; miss = c[2] + c[3] + c[4]; m += miss; if (miss > 0) print miss "\t" $0 } END { print "TOTAL\tcalls " t ", at the site " site ", missed " m }' | sort -t$'\t' -k1,1rn | head -26; } > $T/$n.out; }
p tails $I/big/tails.jl & p small $I/mixed/boxed.jl small & p real $I/mixed/boxed.jl real & p solve $I/mixed/solve.jl & p ode $T/ode.jl & wait
{ header; cat $T/{tails,small,real,solve,ode}.out; } > $H/logs/misses${LABEL:+-$LABEL}.log; rm -r $T
