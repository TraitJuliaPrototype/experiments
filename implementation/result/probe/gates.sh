#!/bin/bash
# Gates on an arm, in the product setting and, with ALL=1, under `all`, side by side, each with its limits; the whole logs in $U/gates-<A>/, one line each to logs/gates-<A>.log
#     [A=result|base] [ALL=1] [PAR=8] tools-local/onnode.sh -c 32 -m 120G -t 1:00:00 -- bash <this> n410 n411 …
A=${A:-result}; [ $A = base ] && { JT=/p/projects/coen/julia-trait-bound/wt/tjoin-julia; ROOT=/p/projects/coen/julia-trait-bound/wt/tjoin-root; }
source "$(dirname "$0")/common.sh"; G=$S/../gates; export J LIB=$ROOT/TraitWorld G TW_ROOT=$ROOT O=$U/gates-$A; mkdir -p $O
one() { g=$1; f=${2:-}; P=$LIB; grep -q "^# project: TraitWorld" $g || P=$G/..; l=$O/$(basename $g .jl)${f:+-all}.log
  timeout -s KILL ${TL:-1500} $J $f --project=$P $g > $l 2>&1 < /dev/null; e=$?; echo "$(basename $g .jl) ${f:-product}: exit $e, $(grep -v '^\s*@\|^ *\[\|^Stacktrace' $l | tail -1 | cut -c1-240)"; }
export -f one; $J --project=$LIB -e 'using TraitWorld' > $O/library.log 2>&1
{ header; for n in "$@"; do for g in $G/$n*.jl; do echo "$g"; [ "${ALL:-0}" = 1 ] && echo "$g --compile-by-facts=all"; done; done | xargs -P ${PAR:-8} -L 1 bash -c 'one "$@"' _ | sort; } | tee $L/gates-$A${LOG:+-$LOG}.log
