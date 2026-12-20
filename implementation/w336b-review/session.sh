#!/bin/bash
# w336b-review (E-704, E-705): on one julia tree and the library at 47e4f2b: the review's earlier probes again
# (../w336-review/prog/variants.jl every way, ../w336-review/prog/nsp347.jl nspfirst twice), prog/invariant.jl's ways
# (threads with -t 4, three rounds), and PkgD336 written to an image and loaded (prog/pkgs, prog/pkgload.jl).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:50:00 -- bash <this> <label> <julia tree> <library tree> [part ...]
# Parts: old invariant pkg cost (default all). Logs: logs/<part>-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
DEP=$R/wt/w336br-depot/session-$label; mkdir -p $DEP $H/logs
export JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_PKG_OFFLINE=true
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)"; }
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
run() { timeout 300 nice -n 10 "$@" 2>&1 | grep -E "^(variants|invariant|pkgload|member checks|ERROR)" | cut -c1-900; }
for part in ${@:-old invariant pkg cost}; do
  L=$H/logs/$part-$label.log; hdr $part > $L
  case $part in
    old)
      for w in nspwide nspalt c197 c197ctl twosets uafield kwc invnestany; do run $J --startup-file=no --project=$LIB $H/../w336-review/prog/variants.jl $w >> $L; done
      for k in 1 2; do JULIA_MEMBER_CHECKS_REPORT=1 run $J --startup-file=no --project=$LIB $H/../w336-review/prog/nsp347.jl nspfirst >> $L; done ;;
    invariant)
      for w in invnsp redef pv3; do JULIA_MEMBER_CHECKS_REPORT=1 run $J --startup-file=no --project=$LIB $H/prog/invariant.jl $w >> $L; done
      for k in 1 2 3; do run $J -t 4 --startup-file=no --project=$LIB $H/prog/invariant.jl threads >> $L; done ;;
    pkg)
      P=$DEP/pkgs; rm -rf $P; mkdir -p $P; cp -r $H/prog/pkgs/PkgD336 $P/; ln -sfn $LIB $P/TraitWorld
      JULIA_LOAD_PATH=$P:@stdlib timeout 600 nice -n 10 $J --startup-file=no -e 'using PkgD336; println("pkgload: image written")' 2>&1 | tail -3 >> $L
      for k in 1 2; do JULIA_MEMBER_CHECKS_REPORT=1 JULIA_LOAD_PATH=$P:@stdlib run $J --startup-file=no $H/prog/pkgload.jl >> $L; done ;;
    cost)
      for k in 1 2 3; do run $J --startup-file=no --project=$LIB $H/prog/invariant.jl cost >> $L; done ;;
  esac
  echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
done
cat $H/logs/*-$label.log
