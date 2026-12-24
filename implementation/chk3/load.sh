#!/bin/bash
# chk3: files of modules that meet (load.jl), each case and order in a session of its own; logs/<file>-<label>-<library>.tsv, and judge.py's judgement.
#     [LIBS="chk3-tw chk2-tw"] [N=8] [RX=regex] tools-local/onnode.sh -c 8 -m 40G -t 1:00:00 -- bash <this> <label> <file.jl…>   (../chk2-review/many1.jl …)
D=$(cd "$(dirname "$0")" && pwd); cd $D; l=$1; shift; N=${N:-8}; export JULIA_NUM_THREADS=1
for L in ${LIBS:-chk3-tw}; do ( export LIB=$L; source ./common.sh; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for f in "$@"; do o=$D/logs/$(basename $f .jl)-$l-$L.tsv; T=$(mktemp -d $W/chk3-tmp/p.XXXX)
    $J --project=$LIB load.jl $f 2>/dev/null | grep -E "${RX:-.}" | awk '{print NR, $0}' > $T/list
    xargs -P $N -L1 bash -c 'timeout 900 '"$J --project=$LIB $D/load.jl $f"' $1 $2 > '$T'/o.$0 2> '$T'/e.$0 || { echo "$1 $2 LOST"; tail -4 '$T'/e.$0 | cut -c1-300; } >> '$T'/o.$0' < $T/list
    { header; while read i n k; do cat $T/o.$i; done < $T/list; } > $o; rm -rf $T; python3 $D/judge.py $o; done ); done
