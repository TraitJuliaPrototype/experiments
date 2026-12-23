#!/bin/bash
# the battery on the final heads: final.sh probes|model|gates|tests <build>
source "$(dirname "$0")/env.sh"; w=$1 b=$2; M=../../../../m510r-exp/implementation/m510-review
case $w in
probes) for x in a refl join older3 older4 images1 state exp ih ih2; do [ $x = images1 ] && continue; TL=900 WIDTH=400 bash $H/one.sh $x $x.jl $b & done; TL=900 WIDTH=400 bash $H/one.sh places places.jl $b & TL=900 WIDTH=400 bash $H/one.sh m510odd $M/odd.jl $b & wait
  bash $H/images.sh $b; bash $H/gate.sh "n223 n224 n226 n227 n229 n233 n234" $b > $H/logs/gates-seven-$b.log 2>&1; PAR=16 bash $H/cover.sh $b wt/$(basename $(tree $b)); bash $H/fuzz.sh 1 32 ${STEPS:-40} $b; TL=600 bash $H/many.sh dispatch 5001 60 32 $b; TL=600 bash $H/many.sh fuzz357 700 6 32 $b; TL=600 bash $H/many.sh fuzz368 700 6 32 $b ;;
model) bash $H/model.sh $b 400 2 1 16; bash $H/model.sh $b 300 3 1 16; bash $H/model.sh $b 400 2 1 16 nolb nodiag ;;
gates) cd $R; { echo "# all gates | $(head_ $b)"; JULIA_DEPOT_PATH=$R/wt/s475r-depot-$b:$R/.julia-depot: LIB=$LIB bash $H/../gates/run_all.sh $(tree $b); } > $H/logs/gates-all-$b.log 2>&1 ;;
tests) use $b; unset JULIA_LOAD_PATH; { echo "# TraitWorld test/runtests.jl | $(head_ $b)"; $J --startup-file=no --project=$LIB $LIB/test/runtests.jl; echo "# exit $?"; } > $H/logs/tests-$b.log 2>&1 ;;
esac
