#!/bin/bash
# m391: one program over builds, K processes each.  [K=1 TH=1 LIMIT=100 PAR=<cores/4> LINES=6 BUILDS="next fix"] probe.sh <log> <program> [args]
. "$(dirname "$0")/lib.sh"; log=$1; P=$2; shift 2; F=$H/prog/$P.jl; [ -f $F ] || F=$H/../w352b/prog/$P.jl; [ -f $F ] || F=$H/../w352b-review/prog/$P.jl; [ -f $F ] || F=$H/../w352-review/prog/$P.jl
T=$(mktemp -p $R/wt/m391-depot); echo "# $P $* | $(date -Is) $(hostname) load $(cut -d' ' -f1-2 /proc/loadavg) | K=${K:-1} -t ${TH:-1} limit ${LIMIT:-100}" > $T
for b in ${BUILDS:-next fix}; do warm $b; E="$(envof $b) $(shim $b) ${EXTRA:-X=1}"; echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $T
  for k in $(seq ${K:-1}); do echo "o=\$(env $E timeout -k 5 ${LIMIT:-100} $(tree $b)/julia -t ${TH:-1} --startup-file=no $F $* 2>&1); rc=\$?; echo \"\$o\" | grep -aE '^$P:|signal \(|rror:|WARNING: Force' | sort | uniq -c | sed 's/^ *1 //' | sort -s -t: -k1,1 | head -${LINES:-6} | cut -c1-400 | sed 's/^/$b $k: /'; echo \"$b $k: exit \$rc\""; done; done > $T.j
{ xargs -P ${PAR:-$(( ${SLURM_CPUS_PER_TASK:-8} / 4 ))} -d '\n' -n 1 bash -c < $T.j | sort -s -V -k1,2 >> $T; } ; ( flock 9; cat $T >> $H/logs/$log.log ) 9> $H/logs/.lock; cat $T; rm -f $T $T.j $H/logs/.lock
