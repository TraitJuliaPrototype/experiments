#!/bin/bash
# chk2-review: a file of pairs, each in both orders, each in a session of its own; logs/<file>-<label>-<library>.tsv
#     [HS=many.jl] [LIBS="chk2-tw ops-tw"] [N=8] [RX=regex] tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this> <file.jl> <label>
D=$(cd "$(dirname "$0")" && pwd); cd $D; f=$1; l=$2; N=${N:-8}; HS=${HS:-pairs.jl}
for L in ${LIBS:-chk2-tw}; do ( export LIB=$L; source ./common.sh; o=$D/logs/$(basename $f .jl)-$l-$L.tsv; T=$(mktemp -d $W/chk2r-tmp/p.XXXX); export JULIA_NUM_THREADS=1
  $J --project=$LIB -e 'using TraitWorld' > $T/pre 2>&1 || tail -3 $T/pre
  $J --project=$LIB $HS $f 2>/dev/null | grep -E "${RX:-.}" | if [ $HS = pairs.jl ]; then while read n; do echo "$n W"; echo "$n L"; done; else cat; fi > $T/list
  xargs -P $N -L1 bash -c 'timeout 900 '"$J --project=$LIB $D/$HS $f"' $0 $1 > '$T'/o.$0.$1 2> '$T'/e.$0.$1 || { echo "$0 $1 LOST"; tail -4 '$T'/e.$0.$1 | cut -c1-300; } >> '$T'/o.$0.$1' < $T/list
  { header; while read n k; do cat $T/o.$n.$k; done < $T/list; } > $o; rm -rf $T ); done
