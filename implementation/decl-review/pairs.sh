#!/bin/bash
# decl-review: files of modules that meet (../chk4/load.jl), each case and order in a session of its own, on both arms; logs/<file>-<arm>.tsv
#     [ARMS="new base"] [N=12] [RX=regex] tools-local/onnode.sh -c 26 -m 100G -t 1:00:00 -- bash <this> <file.jl…>
D=$(cd "$(dirname "$0")" && pwd); N=${N:-12}; export JULIA_NUM_THREADS=1
mkdir -p $D/logs; for A in ${ARMS:-new base}; do ( export ARM=$A; source $D/common.sh; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  for f in "$@"; do o=$D/logs/$(basename $f .jl)-$A.tsv; T=$(mktemp -d $W/decl-rv-tmp/p.XXXX); f=../decl-review/$f
    $J --project=$LIB $D/../chk4/load.jl $f 2>/dev/null | grep -E "${RX:-.}" | awk '{print NR, $0}' > $T/list
    xargs -P $N -L1 bash -c 'timeout 900 '"$J --project=$LIB $D/../chk4/load.jl $f"' $1 $2 > '$T'/o.$0 2> '$T'/e.$0 || { echo "$1 $2 LOST"; tail -4 '$T'/e.$0 | cut -c1-300; } >> '$T'/o.$0' < $T/list
    { header; while read i n k; do cat $T/o.$i; done < $T/list; } > $o; rm -rf $T; python3 $D/../chk4/judge.py $o; done ) & done; wait
