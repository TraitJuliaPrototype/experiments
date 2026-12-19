#!/bin/bash
# W-194 review (E-624, item 3): what the system image and a port's package image keep, on the fix and on next. In the
# review's own depot per tree, TraitWorld and TraitTables (the table port) are precompiled; then instances.jl lists
# every code instance of a fresh process: the system image alone, and after `using TraitWorld, TraitTables`. The lists
# are compared line by line (instances_diff.txt).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:50:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true
P=$R/experiments/implementation/w156/env_demo
L=$H/logs/instances.log; echo "# instances $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | TraitWorld $(git -C $R/TraitWorld log -1 --format=%h) TraitTables $(git -C $R/TraitTables log -1 --format=%h)" > $L
for t in "fix wt/w194-julia" "next julia-next"; do
  set -- $t; J=$R/$2/julia
  export JULIA_DEPOT_PATH=$R/wt/w194-review-depot/img-$1:$R/.julia-depot:
  s=$(date +%s)
  nice -n 10 timeout -s KILL 1500 $J --startup-file=no --project=$P -e 'using TraitWorld, TraitTables' > $H/logs/instances-$1-precompile.out 2>&1
  echo "$1: julia $2 $(git -C $R/$2 log -1 --format=%h); precompile exit $? after $(( $(date +%s) - s )) s" >> $L
  nice -n 10 timeout -s KILL 600 $J --startup-file=no $H/instances.jl $H/logs/instances-$1-sys.txt >> $L 2>&1
  nice -n 10 timeout -s KILL 600 $J --startup-file=no --project=$P $H/instances.jl $H/logs/instances-$1-tables.txt TraitWorld TraitTables >> $L 2>&1
done
cd $H/logs; export LC_ALL=C
echo "system image: $(diff instances-next-sys.txt instances-fix-sys.txt | grep -c '^<') lines only on next, $(diff instances-next-sys.txt instances-fix-sys.txt | grep -c '^>') only on the fix" >> $L
# what loading the two packages adds, per tree, compared
comm -13 instances-fix-sys.txt instances-fix-tables.txt > added-fix.txt
comm -13 instances-next-sys.txt instances-next-tables.txt > added-next.txt
echo "added by the packages: next $(wc -l < added-next.txt), fix $(wc -l < added-fix.txt); $(diff added-next.txt added-fix.txt | grep -c '^<') only on next, $(diff added-next.txt added-fix.txt | grep -c '^>') only on the fix" >> $L
{ diff instances-next-sys.txt instances-fix-sys.txt; echo "== added by the packages"; diff added-next.txt added-fix.txt; } > instances_diff.txt
gzip -f instances-*-sys.txt instances-*-tables.txt added-*.txt
cat $L
