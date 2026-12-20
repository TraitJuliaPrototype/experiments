#!/bin/bash
# w336-review (E-694, E-695): on one julia tree and the library: the stage's probe table again (../w336/session.sh, its
# log copied to logs/positions-<label>.log), the review's variants (prog/variants.jl, each in a fresh process), and the
# member counts at the variants that may raise where `next` returns (JULIA_MEMBER_CHECKS_REPORT=2).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:45:00 -- bash <this> <label> <julia tree> <library tree> [part ...]
# Parts: table variants (default both). Logs: logs/positions-<label>.log, logs/variants-<label>.log.
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; TREE=$2; LTREE=$3; T=$R/$2; LIB=$R/$3; shift 3; J=$T/julia
export JULIA_DEPOT_PATH=$R/wt/w336r-depot/session-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
mkdir -p $H/logs
hdr() { echo "# $1 $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)' 2>/dev/null) library ${LIB#$R/} $(git -C $LIB log -1 --format=%h)"; }
nice -n 10 $J --startup-file=no --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1
for part in ${@:-table variants}; do
  case $part in
    table)
      bash $H/../w336/session.sh review-$label $TREE $LTREE > /dev/null 2>&1
      mv $H/../w336/logs/positions-review-$label.log $H/logs/positions-$label.log ;;
    variants)
      L=$H/logs/variants-$label.log; hdr variants > $L
      for w in uafield ntup twosets pnest kwc invnest invnestany c197 c197ctl c197env boxnest wrapnest pairw vawide vlwide nspwide nspalt hotloop; do
        timeout 300 nice -n 10 $J --startup-file=no --project=$LIB $H/prog/variants.jl $w 2>&1 | cut -c1-900 >> $L
        echo "  exit ${PIPESTATUS[0]}" >> $L
      done
      echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L ;;
  esac
done
cat $H/logs/*-$label.log
