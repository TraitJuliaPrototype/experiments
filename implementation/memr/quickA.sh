#!/bin/bash
# quickA.sh [what ...]: part A's programs and gates, each a job of its own on a compute node (at most 5 at a time)
R=/p/projects/coen/julia-trait-bound; ME=$R/wt/memr-exp/implementation/memr; cd $R; T=/p/tmp/$USER/tw/memr; mkdir -p $T
export SIDE=${SIDE:-memr}; on() { n=$1; shift; tools-local/onnode.sh -c 16 -m 80G -t 2:00:00 -- "$@" > $T/quick-$n.log 2>&1; echo "$n exit $?"; }
for w in "$@"; do case $w in
  first) on first bash $ME/run.sh first programs5.txt programs10.txt programs11.txt programs8.txt & ;;
  second) on second bash $ME/run.sh second programs7.txt programs6.txt programs2.txt programs9.txt programs4.txt & ;;
  third) on third bash $ME/run.sh third programs1.txt programs3.txt & ;;
  missed) on missed bash $ME/run.sh missed $ME/missed.txt & ;; made) on made bash $ME/run.sh made $ME/made.txt $ME/simpler.txt & ;;
  routes2) on routes2 bash $ME/routes.sh 2 & ;; routes3) on routes3 bash $ME/routes.sh 3 & ;;
  d*) IFS=, read -r _ s wide <<< $w; on differs-$s env SIDE=$SIDE WIDE=$wide bash -c "source $ME/env.sh; bash $ME/../mem/differs.sh $s 12 40 > $ME/logs/differs-$s-wide$wide-$SIDE.log 2>&1" & ;;
  n*) on $w bash -c "source $ME/env.sh; \$J --startup-file=no --project=\$TWP $ME/../gates/$w*.jl > $ME/logs/gate-$w-$SIDE.log 2>&1" & ;;
esac; done; wait
