#!/bin/bash
# w316-review (E-680, E-681): in a session, on one julia tree and one library tree: the stage's probe table again
# (../w316/prog/ways.jl, every way), the review's variants (prog/variants.jl), the cross-package way (prog/pkgs, from
# package images), the member hook's trace in a session that loads no trait package (prog/hookcount.jl) and at the box
# (ways.jl boxed), and the box passed on with and without a check made first (prog/boxpass.jl).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> <label> <julia tree> <library tree> [part ...]
# Parts: ways variants variants2 crosspkg hooks boxpass (default all). Logs: logs/<part>-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
DEP=$R/wt/w316r-depot/session-$label; mkdir -p $DEP $H/logs
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)"; }
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for part in ${@:-ways variants variants2 crosspkg hooks boxpass}; do
  L=$H/logs/$part-$label.log; hdr $part > $L
  case $part in
    ways)
      for w in boxed field passed splitw goodbox mfield elem atop qnew rawbox; do
        W316_TYPED=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w316/prog/ways.jl $w 2>&1 | cut -c1-1000 >> $L
        echo "  exit ${PIPESTATUS[0]}" >> $L
      done ;;
    variants)
      for w in closure capture closany ufield utrait uarg tfield both pbox invk invkany convbox world_redef world_below world_fix; do
        W316_TYPED=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/variants.jl $w 2>&1 | cut -c1-1000 >> $L
        echo "  exit ${PIPESTATUS[0]}" >> $L
      done ;;
    variants2)
      for w in seq seq2 absbox tvar varg vecw kw; do
        W316_TYPED=1 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/variants2.jl $w 2>&1 | cut -c1-1000 >> $L
        echo "  exit ${PIPESTATUS[0]}" >> $L
      done ;;
    crosspkg)
      P=$DEP/pkgs; rm -rf $P; mkdir -p $P; cp -r $H/prog/pkgs/PkgA316 $H/prog/pkgs/PkgB316 $P/; ln -sfn $LIB $P/TraitWorld
      JULIA_LOAD_PATH=$P:@stdlib timeout 600 nice -n 10 $J --startup-file=no -e 'using PkgB316; println("crosspkg: images written")' >> $L 2>&1
      echo "  exit $?" >> $L
      JULIA_LOAD_PATH=$P:@stdlib timeout 300 nice -n 10 $J --startup-file=no $H/prog/crosspkg.jl >> $L 2>&1
      echo "  exit $?" >> $L ;;
    hooks)
      JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/hookcount.jl > $H/logs/hooks-$label.trace 2>&1
      echo "hooks: plain workload: exit $?; member note lines $(grep -c '^member note:' $H/logs/hooks-$label.trace); $(grep '^member checks:' $H/logs/hooks-$label.trace | tail -1)" >> $L
      echo "hooks: plain workload: notes naming Dynamic $(grep '^member note:' $H/logs/hooks-$label.trace | grep -c Dynamic)" >> $L
      JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w316/prog/ways.jl boxed > $H/logs/hooks-boxed-$label.trace 2>&1
      echo "hooks: ways.jl boxed: member note lines $(grep -c '^member note:' $H/logs/hooks-boxed-$label.trace); $(grep '^member checks:' $H/logs/hooks-boxed-$label.trace | tail -1)" >> $L
      grep '^member note:' $H/logs/hooks-boxed-$label.trace | sort | uniq -c | sed 's/^/    /' >> $L
      JULIA_MEMBER_CHECKS_REPORT=2 timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/../w316/prog/ways.jl goodbox > $H/logs/hooks-goodbox-$label.trace 2>&1
      echo "hooks: ways.jl goodbox: member note lines $(grep -c '^member note:' $H/logs/hooks-goodbox-$label.trace); $(grep '^member checks:' $H/logs/hooks-goodbox-$label.trace | tail -1)" >> $L
      grep '^member note:' $H/logs/hooks-goodbox-$label.trace | sort | uniq -c | sed 's/^/    /' >> $L ;;
    boxpass)
      for k in 1 2 3; do
        for pre in "" precheck; do
          timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/boxpass.jl $pre 2>&1 | cut -c1-400 >> $L
        done
      done ;;
  esac
  echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
  cat $L
done
