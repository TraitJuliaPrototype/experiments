#!/bin/bash
# decl-review: files of c(name, want, body, calls…) (../chk1-review/harness.jl), on this stage and on its base; logs/<file>-<arm>.tsv
#     [ARMS="new base"] [N=12] [RX=regex] tools-local/onnode.sh -c 26 -m 100G -t 1:00:00 -- bash <this> <file.jl…>
D=$(cd "$(dirname "$0")" && pwd); N=${N:-12}
mkdir -p $D/logs; for A in ${ARMS:-new base}; do ( export ARM=$A; source $D/common.sh; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for f in "$@"; do F=$D/$f; o=$D/logs/$(basename $f .jl)-$A.tsv; T=$(mktemp -d $W/decl-rv-tmp/t.XXXX)
    seq 1 $N | xargs -P $N -I{} bash -c 'timeout 3000 '"$J --project=$LIB $D/../chk1-review/harness.jl $F {}/$N '${RX:-}' > $T/{} 2> $T/{}.err"' || { echo "SHARD {}"; tail -3 '$T'/{}.err | cut -c1-300; } >> '$T'/{}'
    { header; cat $(seq -f "$T/%g" 1 $N) | sort; } > $o; rm -rf $T
    awk -F'\t' -v n=$(basename $o) 'NF>4{k[$4]++} /^SHARD/{s++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print (s ? " SHARDS LOST " s : "")}' $o; done ) & done; wait
