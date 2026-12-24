#!/bin/bash
# builds.sh: the five programs, bundled, into wt/bin-root/out; the log says how long and what each bundle asks for
R=/p/projects/coen/julia-trait-bound; H=$R/wt/bin-exp/implementation/bin; O=$R/wt/bin-root/out; mkdir -p $O
export JULIA_DEPOT_PATH=$R/wt/bin-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/bin-tmp; cd $R/wt/bin-root/work
{ hostname; date -Is; for r in TraitWorld TraitCSV TraitTables TraitMakie TraitDifferentialEquations; do echo "$r $(git -C $R/wt/bin-root/$r log -1 --format=%h)$(git -C $R/wt/bin-root/$r diff --quiet HEAD || echo +dirty)"; done
for a in target table report plot ode; do P=$R/wt/bin-root/experiments/implementation/w156/env_demo; [ $a = target ] && P=$R/wt/bin-root/work
$R/wt/ops-julia2/julia --startup-file=no --project=$P $H/build.jl $a bundle $O/$a 2>&1; done; } > $H/logs/builds.log 2>&1; cat $H/logs/builds.log
