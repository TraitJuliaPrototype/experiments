#!/bin/bash
# the random programs across package images: logs/randimg-<A><-LABEL>.log       A=next|edge tools-local/onnode.sh -c 32 -m 150G -t 2:00:00 -- bash <this> [seeds] [callers] [events] [first]
source "$(dirname "$0")/common.sh"; n=${1:-60}; f=${4:-1}; export PKD=$(mktemp -d -p $TMPDIR img-XXXX) EVENTS=${3:-10}; L=$H/logs/randimg-$A${LABEL:+-$LABEL}.log; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
one() { s=$1; $J --project=$LIB $H/genimg.jl $PKD $s $2 $3 > $PKD/$s.gen 2>&1 || { echo "seed $s CRASH gen" > $PKD/$s.out; return; }
  export JULIA_LOAD_PATH="@:$PKD:@stdlib"; $J --project=$LIB -e "using Re${s}A, Re${s}U; using Re${s}L1; using Re${s}V" > $PKD/$s.pre 2>&1; $J --project=$LIB -e "using Re${s}L2" >> $PKD/$s.pre 2>&1
  for o in A,U,L1,L2,V A,L2,L1,U,V A,L1,V,L2,U A,U,L2,L1,V; do timeout -k 5 900 $J --project=$LIB $H/randimg.jl $s $2 $o >> $PKD/$s.out 2>&1 || echo "seed $s order $o CRASH" >> $PKD/$s.out; done; }
export -f one; export J H; seq $f $((f + n - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "one {} ${2:-8} $EVENTS"
{ header; echo "seeds $f to $((f + n - 1)), callers ${2:-8} in each of three packages, later events $EVENTS in two packages, then six in the session; four orders of loading"; cat $PKD/*.out | grep -a "^STALE\|CRASH\|^ERROR" | cut -c1-700 | head -${SHOW:-120}
  cat $PKD/*.out | grep -a "^seed.*stale" | awk '{for (i = 4; i < NF; i++) if ($i ~ /^(asked|stale)$/) s[$i] += $(i+1); w += ($NF > 0); n++} END {printf "SUM runs %d, with a stale answer %d", n, w; for (k in s) printf ", %s %d", k, s[k]; print ""}'
  echo "STALE after a load: $(cat $PKD/*.out | grep -a '^STALE' | grep -c 'after `using'), after an event in the session: $(cat $PKD/*.out | grep -a '^STALE' | grep -vc 'after `using')"; } > $L; head -1 $L; tail -2 $L; echo $PKD
