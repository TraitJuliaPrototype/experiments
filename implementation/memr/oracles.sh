#!/bin/bash
# oracles.sh <label> [job ...]: the nine oracles on this stage's build (engine off), as five jobs with a depot each: restartable
R=/p/projects/coen/julia-trait-bound; S=/p/tmp/$USER/tw/memr; T=$S; mkdir -p $S; cd $R/wt/memr-root; export LIB=TraitWorld; label=$1; shift
go() { n=$1; shift; DEPOT=../../../tmp/$USER/tw/memr/orc-depot-$n CORES=$C MEM=80G TIME=3:00:00 bash experiments/tools/oracles/oracles.sh ${TREE:-wt/memr-julia} $label "$@" > $T/$label-orc-$n.log 2>&1; echo "$n exit $? $(date +%T)"; }
for j in ${@:-gates rec lib suites mb corpus scan}; do case $j in
  gates) C=16 go gates gates & ;; rec) C=16 go rec record & ;; lib) C=12 go lib lib base & ;; suites) C=12 go suites suites & ;;
  mb) C=8 go mb mbuilds & ;; corpus) C=8 go corpus corpus & ;; scan) C=8 go scan scan sagc & ;;
esac; done; wait
