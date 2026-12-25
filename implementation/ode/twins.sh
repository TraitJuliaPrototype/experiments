#!/bin/bash
# ode: the twins of the earlier reviews (../decl/twins.sh) on the library of this stage and of its base; logs/tw-<file>-<label>-<library>.tsv.
#     tools-local/onnode.sh -c 26 -m 100G -t 1:30:00 -- bash <this> <label> <file.jl…>, then ../decl/cmp.py <base.tsv> <new.tsv>
D=$(cd "$(dirname "$0")/../decl" && pwd); O=$(cd "$(dirname "$0")" && pwd)/logs; cd $D; l=$1; shift; N=${N:-12}; L0=${LIBS:-ode-tw ode-base-tw}; export JT=${JT:-/p/projects/coen/julia-trait-bound/wt/rec-julia} DB=/p/projects/coen/julia-trait-bound/wt/ode-depot/twins
for L in $L0; do ( export LIB=wt/$L; source ./common.sh; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for f in "$@"; do F=$D/../chk1-review/$f; [ -f $F ] || F=$D/../chk1/$f; [ -f $F ] || F=$D/../chk2/$f; [ -f $F ] || F=$D/../chk3/$f; [ -f $F ] || F=$D/../chk4/$f; [ -f $F ] || F=$D/$f; o=$O/tw-$(basename $f .jl)-$l-$L.tsv; T=$(mktemp -d $W/ode-tmp/tw.XXXX); n=$N
    [ -z "${FRESH:-}" ] || n=$($J -e 'n = 0; c(a...; k...) = (global n += 1); include(ARGS[1]); println(n)' $F 2>/dev/null | tail -1)
    seq 1 $n | xargs -P $N -I{} bash -c 'timeout 3000 '"$J --project=$LIB $D/../chk1-review/harness.jl $F {}/$n '${RX:-}' > $T/{} 2> $T/{}.err"' || { echo "SHARD {}"; tail -3 '$T'/{}.err | cut -c1-300; } >> '$T'/{}'
    { header; cat $(seq -f "$T/%g" 1 $n); } > $o; rm -rf $T
    awk -F'\t' -v n=$(basename $o) 'NF>4{k[$4]++} /^SHARD/{s++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print (s ? " SHARDS LOST " s : "")}' $o; done ) & done; wait
