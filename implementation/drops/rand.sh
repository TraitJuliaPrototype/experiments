#!/bin/bash
# the random lookups in a session.   A=base|stage tools-local/onnode.sh -c 32 -m 100G -t 1:00:00 -- bash <this> [seeds] [lookups] [events] [first]
source "$(dirname "$0")/common.sh"; n=${1:-200}; t=$(mktemp -d -p $TMPDIR rand-XXXX); L=$H/logs/rand-$A${LABEL:+-$LABEL}.log; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1; f=${4:-1}
seq $f $((f + n - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "timeout -k 5 900 $J --project=$LIB $H/rand.jl {} ${2:-60} ${3:-20} > $t/{} 2>&1 || echo \"seed {} CRASH\" >> $t/{}"
{ header; echo "seeds $f to $((f + n - 1)), lookups ${2:-60}, events ${3:-20}"; cat $(ls $t/* | sort -V) | grep -a "^STALE\|^    \|CRASH\|^ERROR" | head -${SHOW:-120}
  cat $t/* | grep -a "^seed.*stale" | awk '{for (i = 1; i < NF; i++) if ($i ~ /^(lookups|codes|ended-right|ended-early|loose|stale|pairs|wide)$/) s[$i] += $(i+1); n++} END {printf "SUM seeds %d", n; for (k in s) printf ", %s %d", k, s[k]; print ""}'; } > $L; head -1 $L; tail -1 $L; echo $t
