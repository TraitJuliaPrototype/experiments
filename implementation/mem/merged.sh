#!/bin/bash
# mem with next fb7cd8f45d: built, then all nine oracles
R=/p/projects/coen/julia-trait-bound; cd $R; T=$R/wt/mem-tmp
tools-local/onnode.sh -c 32 -m 60G -t 1:30:00 -- tools-local/build.sh $R/wt/mem-julia > $T/merged-build.log 2>&1; tail -1 $R/wt/mem-julia/tw-build.log
grep -q "BUILD EXIT 0" $R/wt/mem-julia/tw-build.log || exit 1
cd $R/wt/mem-root; export LIB=TraitWorld
go() { n=$1; shift; DEPOT=wt/memm-orc-depot-$n CORES=16 MEM=80G TIME=2:00:00 bash experiments/tools/oracles/oracles.sh wt/mem-julia memm "$@" > $T/memm-orc-$n.log 2>&1; echo "$n exit $?"; }
go corpus corpus & go rec record & go gates gates & go lib lib base & go suites suites & go mb mbuilds & go scan scan sagc & wait
