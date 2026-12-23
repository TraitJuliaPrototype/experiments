#!/bin/bash
# m391 (E-845): prog/points.jl over builds and scenarios.  [BUILDS="next fix" SC="block func" P=16 LIMIT=240] points.sh trace|run <log>
. "$(dirname "$0")/lib.sh"; mode=$1; log=$H/logs/$2.log; mkdir -p $R/wt/m391-depot; T=$(mktemp -d -p $R/wt/m391-depot) || exit 1; echo "# points $mode | $(date -Is) $(hostname) | P=${P:-16} depth ${IP_DEPTH:-6}" >> $log
one() { local b=$1 s=$2 p=$3 i=1 n=0 o; while [ $n -lt 400 ]; do n=$((n+1))
    env $4 timeout -s KILL ${LIMIT:-240} $5/julia -t 2,0 --startup-file=no $H/prog/points.jl $s run $p ${P:-16} $i > $6 2>&1; rc=$?
    grep -aE '^points:|signal|rror:' $6 | grep -av ' next [0-9]*$' | cut -c1-900 | sed "s/^/$b: /"
    o=$(grep -a '^points: .* next [0-9]*$' $6 | tail -1 | sed 's/.* //')
    if [ $rc = 3 ] && [ -n "$o" ]; then i=$o
    elif [ $rc != 0 ]; then echo "$b: points: $s $p: exit $rc: $(tail -c 300 $6 | tr '\n' ' ')"; break
    else break; fi; done; }
put() { ( flock 9; cat >> $LOG ) 9> $LOG.lock; }
export -f one put; export H P LIMIT LOG=$log
for b in ${BUILDS:-next}; do mkdir -p $R/wt/m391-depot; warm $b; E="$(envof $b) $(shim $b) IP_DEPTH=${IP_DEPTH:-6}"; t=$(tree $b); echo "# $b: $($t/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log
  for s in ${SC:-block}; do if [ $mode = trace ]; then echo "env $E timeout -s KILL ${LIMIT:-240} $t/julia -t 2,0 --startup-file=no $H/prog/points.jl $s trace 2>&1 | sed 's/^/$b: /' | put"
    else for p in $(seq ${P:-16}); do echo "one $b $s $p '$E' $t $T/o.$b.$s.$p | put"; done; fi; done; done > $T/jobs
xargs -P ${PAR:-${SLURM_CPUS_PER_TASK:-4}} -d '\n' -n 1 bash -c < $T/jobs; rm -rf $T $log.lock
