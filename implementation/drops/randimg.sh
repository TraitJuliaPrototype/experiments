#!/bin/bash
# the random lookups across package images.   A=base|stage tools-local/onnode.sh -c 32 -m 150G -t 2:00:00 -- bash <this> [seeds] [lookups] [events] [first]
source "$(dirname "$0")/common.sh"; n=${1:-60}; f=${4:-1}; export LIB PKD=$(mktemp -d -p $TMPDIR img-XXXX); L=$H/logs/randimg-$A${LABEL:+-$LABEL}.log
$J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1; one() { s=$1; $J --project=$LIB $H/genimg.jl $PKD $s $2 $3 > $PKD/$s.gen 2>&1 || { echo "seed $s CRASH gen" > $PKD/$s.out; return; }
  export JULIA_LOAD_PATH="@:$PKD:@stdlib"; $J --project=$LIB -e "using Rd${s}A, Rd${s}U; using Rd${s}L1; using Rd${s}V" > $PKD/$s.pre 2>&1; $J --project=$LIB -e "using Rd${s}L2" >> $PKD/$s.pre 2>&1
  for o in A,U,L1,L2,V A,L2,L1,U,V A,L1,V,L2,U A,U,L2,L1,V; do timeout -k 5 900 $J --project=$LIB $H/randimg.jl $s $o >> $PKD/$s.out 2>&1 || echo "seed $s order $o CRASH" >> $PKD/$s.out; done; }
export -f one; export J H LIB PKD; seq $f $((f + n - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "one {} ${2:-60} ${3:-16}"
{ header; echo "seeds $f to $((f + n - 1)), lookups ${2:-60}, later memberships ${3:-16}; four orders of loading"; cat $PKD/*.out | grep -a "^STALE\|^LOST\|^    \|CRASH\|^ERROR" | head -${SHOW:-160}
  cat $PKD/*.out | grep -a "^seed.*stale" | awk '{for (i = 4; i < NF; i++) if ($i ~ /^(codes|lost|ended|early|loose|stale)$/) s[$i] += $(i+1); n++} END {printf "SUM runs %d", n; for (k in s) printf ", %s %d", k, s[k]; print ""}'; } > $L; head -1 $L; tail -1 $L; echo $PKD
