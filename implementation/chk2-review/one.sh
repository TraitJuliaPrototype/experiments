#!/bin/bash
# chk2-review: a file of cases (../chk1-review/harness.jl) on given libraries, or with SCRIPT=1 a program alone.   [LIBS=…] [N=8] [SCRIPT=1] onnode.sh … -- bash <this> <file.jl> <label> [args]
D=$(cd "$(dirname "$0")" && pwd); cd $D; f=$1; l=$2; shift 2; N=${N:-8}
for L in ${LIBS:-chk2-tw}; do ( export LIB=$L; source ./common.sh; o=$D/logs/$(basename $f .jl)-$l-$L; export JULIA_NUM_THREADS=1
  $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  if [ -n "${SCRIPT:-}" ]; then { header; timeout 1500 $J --project=$LIB $f "$@" 2>&1; echo "exit $?"; } > $o.log; exit; fi
  T=$(mktemp -d $W/chk2r-tmp/c.XXXX); seq 1 $N | xargs -P $N -I{} bash -c 'timeout 1500 '"$J --project=$LIB $D/../chk1-review/harness.jl $D/$f {}/$N"' > '$T'/{} 2> '$T'/{}.e || { echo "SHARD {}"; tail -3 '$T'/{}.e | cut -c1-300; } >> '$T'/{}'
  { header; cat $(seq -f "$T/%g" 1 $N); } > $o.tsv; rm -rf $T; awk -F'\t' -v n=$(basename $o) 'NF>4{k[$4]++} /^SHARD/{s++} END{printf "%s:", n; for(x in k) printf " %s %d;", x, k[x]; print (s ? " SHARDS LOST " s : "")}' $o.tsv ); done
