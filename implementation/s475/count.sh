#!/bin/bash
# E-889: the pairs of methods whose order the rule changes, in the library and the demonstrators' packages: count.jl on the
# control and the stage's build, compared.     count.sh <julia label: base|fix>... ; the comparison needs both
#     tools-local/onnode.sh -c 16 -m 80G -t 1:30:00 -- bash <this> base fix
source "$(dirname "$0")/env.sh"; L=$H/logs/count.log
P="TraitWorld TraitTables TraitMakie TraitDifferentialEquations"; X=$R/wt/s475-depot-base/out; mkdir -p $X
for b in "$@"; do for p in $P; do ( use $b; unset JULIA_LOAD_PATH; $J --startup-file=no --project=$R/$p $H/prog/count.jl $X/count-$p.$b $p > $X/count-$p.$b.txt 2>&1 ) & done; done; wait
{ echo "# count | $(head_ base) | $(head_ fix)"; echo "# library and packages: the workspace's checkouts, TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)"
  for p in $P; do for b in base fix; do echo "$b: $(tail -1 $X/count-$p.$b.txt | cut -c1-300)"; done
    diff $X/count-$p.base $X/count-$p.fix > $X/count-$p.diff; echo "$p: pairs whose order differs $(grep -c '^>' $X/count-$p.diff)"
    paste -d' ' <(grep '^<' $X/count-$p.diff | sed 's/^< \([a-z]*\) .*/\1/') <(grep '^>' $X/count-$p.diff | sed 's/^> \([a-z]*\) .*/\1/') | sort | uniq -c | sed 's/^/    before, after: /'
    grep '^>' $X/count-$p.diff | cut -c1-420 | head -${SHOW:-12}; done; } > $L; cat $L
