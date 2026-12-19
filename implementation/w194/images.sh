#!/bin/bash
# W-194 (E-620, the image question): the named instances package images follow. In a depot of its own, the
# demonstrators' packages (w156/env_demo: TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV) are
# precompiled on a julia tree; then each one's image is written again by `Base.compilecache` with the queue's report
# (JULIA_NAMED_INSTANCES_REPORT=1), its process writing to this one's streams. Counts per package and summed over the
# queues; each instance left listed. A queue that names no instance prints nothing. The control: pkg/PkgGrow (gate n120).
#     tools-local/onnode.sh -c 8 -m 32G -t 1:00:00 -- bash <this> <label> <julia tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; J=$T/julia
D=$R/wt/w194-depot-images-$label; rm -rf $D; mkdir -p $D
L=$H/logs/images-$label.log
echo "# images $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $T log -1 --format=%h) TraitWorld $(git -C $R/TraitWorld log -1 --format=%h)" > $L
# the packages' images first, without the report (their dependencies); then each package's image written again by
# `Base.compilecache`, whose process writes to this one's streams, with the report on
export JULIA_DEPOT_PATH=$D:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=4
P=$R/experiments/implementation/w156/env_demo
nice -n 10 timeout -s KILL 2400 $J --startup-file=no --project=$P -e 'using TraitWorld, TraitDifferentialEquations, TraitTables, TraitCSV' > $H/logs/images-$label.out 2>&1
JULIA_NAMED_INSTANCES_REPORT=1 nice -n 10 timeout -s KILL 2400 $J --startup-file=no --project=$P -e '
  for name in ("TraitWorld", "TraitDifferentialEquations", "TraitTables", "TraitCSV")
      id = Base.identify_package(name)
      id === nothing && (println("no package ", name); continue)
      println(stderr, "IMAGE ", name); flush(stderr)
      Base.compilecache(id)
  end
  println("written")' >> $H/logs/images-$label.out 2>&1
# the control: PkgGrow (gate n120), whose image's queue names instances, written the same way
JULIA_NAMED_INSTANCES_REPORT=1 JULIA_LOAD_PATH=$H/pkg:@stdlib nice -n 10 timeout -s KILL 300 $J --startup-file=no -e '
  println(stderr, "IMAGE PkgGrow"); flush(stderr)
  Base.compilecache(Base.identify_package("PkgGrow"))
  println("written")' >> $H/logs/images-$label.out 2>&1
echo "exit $?" >> $L
awk '/^IMAGE /{p=$2} /^named instances:/{n[p]+=$3; f[p]+=$5; l[p]+=$8} END {for (k in n) print "  " k ": named " n[k] ", followed " f[k] ", left unresolved " l[k]}' $H/logs/images-$label.out >> $L
grep -E "^\s*named instances:" $H/logs/images-$label.out | awk '{n+=$3; f+=$5; l+=$8} END {print "named instances (summed over " NR " queues): " n+0 ", followed " f+0 ", left unresolved " l+0}' >> $L
grep -E "^\s*left:" $H/logs/images-$label.out | cut -c1-200 >> $L
grep -E "^(written|no package)" $H/logs/images-$label.out >> $L
cat $L
