#!/bin/bash
# the environments of an arm (base|stage): comp's typed packages, and the path's four ports at their merged heads (wt/rec-root); their images.   onnode.sh -c 8 -m 40G -t 40:00 -- bash <this> <arm…>
source "$(dirname "$0")/common.sh"; U=$R/wt/ux1-root/work
for a in "$@"; do ( tree $a; export R JULIA_LOAD_PATH=; W1=$W/env-$a; mkdir -p $W1/ports $W1/comp; python3 $H/../comp/setup.py $W1/comp $L; ln -sfn env-typed-$(basename $L) $W1/comp/typed
  for f in Project.toml Manifest.toml; do sed "s#\"\.\./TraitWorld\"#\"$L\"#; s#\"\.\./Trait#\"$R/wt/rec-root/Trait#" $U/$f > $W1/ports/$f; done; cp $R/wt/ux1-root/work-on/LocalPreferences.toml $W1/ports/
  pk ports; $J --project=$P -e "using TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"
  pk comp; $J --project=$P -e "using Lab, TraitWorld" ) > $W/envs-$a.log 2>&1 & done; wait; tail -n 3 $W/envs-*.log
