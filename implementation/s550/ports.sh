#!/bin/bash
# E-942 (c): what the report prints for the library, the ports, the forks and the four demonstrators, each built and loaded in a
# depot of its own, then asked over all methods (prog/all.jl). TW_ROOT is a root whose TraitWorld is the library with the report.
#     TW_ROOT=<root> tools-local/onnode.sh -c 16 -m 60G -t 2:00:00 -- bash <this>       (JULIA_TW_STRICT=1: strict)
source "$(dirname "$0")/env.sh"; S=${JULIA_TW_STRICT:+-strict}; D=$R/wt/s550-depot-ports$S; rm -rf $D; mkdir -p $D $H/logs/ports
export JULIA_DEPOT_PATH=$D:$R/.julia-depot:; unset JULIA_LOAD_PATH; O=$(mktemp -d)
awk 'BEGIN { print "id,x,y,name"; for (i = 1; i <= 500; i++) printf "%d,%.3f,%.3f,n%d\n", i, i*0.1, 100-i*0.05, i%7 }' > $O/t.csv
one() { local l=$1; shift; { echo "# $l${S:+ (strict)} | $(head_ with)"; timeout -k 5 3000 $J --startup-file=no "$@" 2>&1; echo "# exit $?"; } | cut -c1-900 > $H/logs/ports/$l$S.log; }
X=$R/experiments/implementation; A=$X/w135/apps; P=$X/w156/env_demo; M='include(ARGS[1]); exit(main(ARGS[2:end]))'
one TraitWorld --project=$R/TraitWorld $H/prog/all.jl
one TraitTables --project=$R/TraitTables $H/prog/all.jl TraitTables &
one TraitMakie --project=$R/TraitMakie $H/prog/all.jl TraitMakie &
one TraitDifferentialEquations --project=$R/TraitDifferentialEquations $H/prog/all.jl TraitDifferentialEquations &
one forks --project=$R/forks/env_forks $H/prog/all.jl DataFrames CSV & wait
one TraitCSV --project=$R/TraitCSV $H/prog/all.jl TraitCSV
one app-table --project=$P -e "$M" $A/table.jl $O/t.csv & one app-ode --project=$P -e "$M" $A/ode.jl &
one app-report --project=$P -e "$M" $A/report.jl $R/experiments/interfaces/App/data/sample.csv $O/s.png & wait
one app-plot --project=$P -e "$M" $A/plot.jl $O/p.png
rm -rf $O
for f in $H/logs/ports/*$S.log; do case $S$f in *-strict.log) [ -n "$S" ] || continue ;; esac
  echo "$(basename $f .log): said $(grep -c 'would decide it' $f), strict's refusals $(grep -cE 'refused|refuses|ImplementError|PirateError|strict mode:' $f), $(tail -1 $f) $(grep -o 'methods with a closed twin.*' $f)"; done
