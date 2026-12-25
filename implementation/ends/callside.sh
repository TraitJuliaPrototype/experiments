#!/bin/bash
# callside.jl, a process a row.   A=base|stage tools-local/onnode.sh -c 8 -- callside.sh
source "$(dirname "$0")/common.sh"; cd $H; L=$H/logs/callside-$A.log; t=$(mktemp -d -p $TMPDIR); $J -e 'using TraitWorld' > /dev/null 2>&1
seq 1 26 | xargs -P 8 -I{} bash -c "$J callside.jl {} > $t/{} 2>/dev/null; r=\$?; [ \$r = 0 ] || echo \"{} EXIT \$r   WRONG\" >> $t/{}"
{ header; for i in $(seq 26); do cat $t/$i; done; echo "rows 26, wrong $(cat $t/* | grep -c WRONG)"; } > $L; cat $L
