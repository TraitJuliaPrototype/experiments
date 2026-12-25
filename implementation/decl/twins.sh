#!/bin/bash
# decl: the twins of the review (../chk1-review, its harness unchanged) and of this stage's repairs, on given libraries, in shards; logs/tw-<file>-<label>-<library>.tsv.
#     [LIBS="decl-tw sc2-tw sc2-tw"] [N=12] [RX=regex] [FRESH=1: a session for each program] tools-local/onnode.sh -c 26 -m 100G -t 1:00:00 -- bash <this> <label> <file.jl…>
D=$(cd "$(dirname "$0")" && pwd); cd $D; l=$1; shift; N=${N:-12}; L0=${LIBS:-decl-tw}
for L in $L0; do ( export LIB=wt/$L; source ./common.sh; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for f in "$@"; do F=$D/../chk1-review/$f; [ -f $F ] || F=$D/../chk1/$f; [ -f $F ] || F=$D/../chk2/$f; [ -f $F ] || F=$D/../chk3/$f; [ -f $F ] || F=$D/../chk4/$f; [ -f $F ] || F=$D/$f; o=$D/logs/tw-$(basename $f .jl)-$l-$L.tsv; T=$(mktemp -d $W/decl-tmp/tw.XXXX); n=$N
    [ -z "${FRESH:-}" ] || n=$($J -e 'n = 0; c(a...; k...) = (global n += 1); include(ARGS[1]); println(n)' $F 2>/dev/null | tail -1)
    seq 1 $n | xargs -P $N -I{} bash -c 'timeout 3000 '"$J --project=$LIB $D/../chk1-review/harness.jl $F {}/$n '${RX:-}' > $T/{} 2> $T/{}.err"' || { echo "SHARD {}"; tail -3 '$T'/{}.err | cut -c1-300; } >> '$T'/{}'
    { header; cat $(seq -f "$T/%g" 1 $n); } > $o; rm -rf $T
    awk -F'\t' -v n=$(basename $o) 'NF>4{k[$4]++} /^SHARD/{s++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print (s ? " SHARDS LOST " s : "")}' $o; done ) & done; wait
