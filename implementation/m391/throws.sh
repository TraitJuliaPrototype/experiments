#!/bin/bash
# m391 (E-847): prog/throws.jl over builds, and their difference.   [BUILDS="next fix"] throws.sh <log>
. "$(dirname "$0")/lib.sh"; log=$H/logs/$1.log; T=$(mktemp -d -p $R/wt/m391-depot); echo "# throws | $(date -Is) $(hostname)" > $log
for b in ${BUILDS:-next fix}; do warm $b; echo "# $b: $($(tree $b)/julia -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $log
  env $(envof $b) timeout -k 5 ${LIMIT:-300} $(tree $b)/julia -t 2,0 --startup-file=no $H/prog/throws.jl > $T/$b 2> $T/$b.err; echo "exit $?" >> $T/$b; sed "s/^/$b: /" $T/$b >> $log
  grep -a "Internal error\|signal" $T/$b.err | sort | uniq -c | sed "s/^/$b: stderr: /" >> $log; done
set -- ${BUILDS:-next fix}; [ -n "$2" ] && { echo "# diff $1 $2 (nothing: the same lines)"; diff $T/$1 $T/$2 && echo "the same $(wc -l < $T/$1) lines"; } >> $log; rm -rf $T; cat $log | cut -c1-420
