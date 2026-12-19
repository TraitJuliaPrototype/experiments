#!/bin/bash
# m305 (W-196, E-628), from ../w194 (W-194, E-623): the corpus, the library's files and the given gates on a julia tree (JT, default wt/m305-julia;
# the base: JT=julia-next) with a library (LIB, default the workspace's TraitWorld, unified 929d206), each with a depot
# of its own (DEPOT) in front of the workspace's. With SHADOW=1 the record's shadow log is on
# (JULIA_RECORD_SHADOW=logs/shadow-<label>.log).
#     tools-local/onnode.sh -c 8 -t 1:30:00 -- bash <this> <label> [corpus] [lib] [gate patterns…] ['*' for every gate]
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1
L=$H/logs/check-$label.log
JT=${JT:-wt/m305-julia}; J=$R/$JT/julia; LIB=$R/${LIB:-TraitWorld}
export JULIA_DEPOT_PATH=$R/${DEPOT:-wt/m305-depot}:$R/.julia-depot:
if [ "${SHADOW:-0}" = 1 ]; then export JULIA_RECORD_SHADOW=$H/logs/shadow-$label.log; : > $JULIA_RECORD_SHADOW; fi
echo "# check $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $JT (built $($J --startup-file=no -e "print(Base.GIT_VERSION_INFO.commit_short)" 2>/dev/null)) TraitWorld $(git -C $LIB log -1 --format=%h)$(git -C $LIB diff --quiet || echo +dirty) experiments $(git -C $R/experiments log -1 --format=%h) shadow ${SHADOW:-0}" > $L
for a in "$@"; do
  case $a in
    corpus) echo "## corpus" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/must-refuse/run.jl -v >> $L 2>&1 ;;
    lib) echo "## libeach" >> $L; JULIA_MEMBER_CHECKS_REPORT=1 nice -n 10 $J --startup-file=no --project=$LIB $R/experiments/implementation/ft3/libtests.jl $LIB >> $L 2>&1
         echo "libeach $(bash $H/counts.sh $L)" >> $L ;;
    all) echo "## gates (all)" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/$JT >> $L 2>&1 ;;
    wt:*) # the stage's own gates (this worktree's gates/, which the workspace's run_all.sh does not see)
      p=${a#wt:}; echo "## the stage's gates $p" >> $L; wp=0; wf=0
      for g in $H/../gates/$p.jl; do
        proj="--project=$R/experiments/implementation"; grep -q '^# project: TraitWorld' $g && proj="--project=$LIB"
        out=$(nice -n 10 $J --startup-file=no $proj $g 2>&1 < /dev/null); rc=$?
        echo "$out" > $H/logs/gate-$label-$(basename $g .jl).log
        if [ $rc = 0 ]; then echo "PASS $(basename $g)" >> $L; wp=$((wp+1)); else echo "FAIL $(basename $g) (exit $rc)" >> $L; echo "$out" | tail -15 | sed 's/^/    /' >> $L; wf=$((wf+1)); fi
      done
      echo "gates: $wp passed, $wf failed (the stage's)" >> $L ;;
    *) echo "## gates $a" >> $L; TW_ROOT=$R LIB=$LIB bash $R/experiments/implementation/gates/run_all.sh $R/$JT "$a" >> $L 2>&1 ;;
  esac
done
grep -E "^(rows:|FAIL|files:|gates:|stage gates:|libeach member)" $L
