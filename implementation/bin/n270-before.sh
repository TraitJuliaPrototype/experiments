#!/bin/bash
# n270-before.sh: gate n270 on the library before this stage (plain.sh's clone at 76fc0f6): it must fail
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; B=$R/wt/bin-tmp/tw-base
export JULIA_DEPOT_PATH=$R/wt/bin-depot-before:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp
{ hostname; date -Is; echo "TraitWorld $(git -C $B log -1 --format=%h)"; $R/wt/ops-julia2/julia --startup-file=no --project=$B $H/../gates/n270_a_program_to_give_away.jl; echo "exit $?"; } > $H/logs/n270-before.log 2>&1; cat $H/logs/n270-before.log
