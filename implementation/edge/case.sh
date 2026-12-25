#!/bin/bash
# the case of finding 1009 (../firstuse/stale.jl) and gates n322 and n323 on both arms: logs/case-<A>.log      tools-local/onnode.sh -c 8 -m 48G -t 30:00 -- bash <this>
for A in next edge; do ( export A; source "$(dirname "$0")/common.sh"; L=$H/logs/case-$A.log; T=$(mktemp -d -p $TMPDIR case-XXXX); $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
  $J --project=$LIB $I/firstuse/stale.jl > $T/stale 2>&1 & for g in n322 n323; do $J --project=$LIB $I/gates/${g}_*.jl > $T/$g 2>&1 & done; wait
  { header; echo "== firstuse/stale.jl: $(grep -c "| after" $T/stale) rows, $(grep -c STALE $T/stale) stale"; cat $T/stale; for g in n322 n323; do echo "== $g"; grep "^PASS\|^FAIL\|^$g\|^ERROR" $T/$g | cut -c1-250; done; } > $L; grep "^==\|^n32" $L | sed "s/^/$A: /" ) & done; wait
