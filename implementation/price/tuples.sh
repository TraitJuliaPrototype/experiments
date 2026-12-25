#!/bin/bash
# tuples.sh: the thirteen programs and p4's small loops with a proxy of a rule that is not in the design (test build wt/price-lab, never merged): reading a tuple
# whose elements' types are not known is a fact (proxy 1: `getindex`, `indexed_iterate`); any function of Base at such a tuple (proxy 2). The proxy is switched on in
# the running session, so the system image's own code is compiled without it: what a program calls of Base at its own types is compiled anew, `print` is not.
#   tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); N=${N:-3}; L=$H/logs/tuples.log; T=$H/../big/tails.jl
for k in 1 2; do echo "Base.Compiler.TUPLE_PROXY[] = $k" > /p/projects/coen/julia-trait-bound/wt/price-tmp/proxy$k.jl; done
one() { ( export A=$1; source $H/common.sh; echo "### $2 run $5"; TAILS_SEAL=$4 $J $3 $T 2>&1 ); }
{ for A in plain price-lab; do ( export A; source $H/common.sh; header ); done; P=/p/projects/coen/julia-trait-bound/wt/price-tmp; F=--compile-by-facts=all
for i in $(seq 1 $N); do one plain plain "" 0 $i; one price-lab product "" 0 $i; one price-lab all $F 0 $i; one price-lab sealed $F 1 $i
  one price-lab all-proxy1 "$F -L $P/proxy1.jl" 0 $i; one price-lab sealed-proxy1 "$F -L $P/proxy1.jl" 1 $i; one price-lab sealed-proxy2 "$F -L $P/proxy2.jl" 1 $i; done
for s in "" "$F" "$F -L $P/proxy1.jl"; do echo "## dispatch.jl, setting: ${s:-product}"; ( A=price-lab; source $H/common.sh; $J $s $H/dispatch.jl ); done
echo "## dispatch.jl, v1.13.2"; ( A=plain; source $H/common.sh; $J $H/dispatch.jl ); cat /proc/loadavg; } > $L 2>&1; python3 $H/tails.py $L >> $L; sed -n '/^SUM/,/^FIRST/p' $L
