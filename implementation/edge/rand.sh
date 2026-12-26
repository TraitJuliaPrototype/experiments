#!/bin/bash
# the random programs in a session: logs/rand-<A><-LABEL>.log       A=next|edge tools-local/onnode.sh -c 32 -m 100G -t 1:00:00 -- bash <this> [seeds] [callers] [events] [first]
source "$(dirname "$0")/common.sh"; n=${1:-200}; f=${4:-1}; t=$(mktemp -d -p $TMPDIR rand-XXXX); L=$H/logs/rand-$A${LABEL:+-$LABEL}.log; $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
seq $f $((f + n - 1)) | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c "timeout -k 5 900 $J --project=$LIB $H/rand.jl {} ${2:-12} ${3:-10} > $t/{} 2>&1 || echo \"seed {} CRASH\" >> $t/{}"
{ header; echo "seeds $f to $((f + n - 1)), callers ${2:-12}, events ${3:-10}"; cat $(ls $t/* | sort -V) | grep -a "^STALE\|^COPY\|^    \|CRASH\|^ERROR\|^NOT" | cut -c1-900 | head -${SHOW:-150}
  cat $t/* | grep -a "^seed.*stale" | awk '{for (i = 1; i < NF; i++) if ($i ~ /^(events|asked|copies|stale)$/) s[$i] += $(i+1); st = 0; for (i = 1; i < NF; i++) if ($i == "stale" && $(i+1) + 0 > 0) st = 1; w += st; n++} END {printf "SUM seeds %d, with a stale answer %d", n, w; for (k in s) printf ", %s %d", k, s[k]; print ""}'
  for w in forms events; do cat $t/* | grep -a "^seed.*stale" | sed "s/.*; $w //; s/;.*//" | tr ' ' '\n' | awk -v w=$w 'NF {if ($1 ~ /^[0-9]+$/) c[k] += $1; else k = $1} END {printf "STALE by %s:", w; for (k in c) printf " %s %d", k, c[k]; print ""}'; done
  grep -ah "^seed.*stale" $t/* | sed 's/.*other errors //' | sort | uniq -c | sort -rn | head -12; } > $L; head -1 $L; grep -a "^SUM\|^STALE by" $L; echo $t
