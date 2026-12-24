#!/bin/bash
# uses.sh: the counts of uses.jl for the path's packages (in stage sch's root of links) and for comp's five, into logs/
R=/p/projects/coen/julia-trait-bound; S=$R/experiments/implementation/surf
( PROJ=work $R/wt/sch-exp/implementation/sch/j.sh $S/uses.jl TraitTables TraitTables.TableCore TraitCSV TraitCSV.CSVCore TraitMakie TraitMakie.PlotCore \
  TraitDifferentialEquations TraitDifferentialEquations.ODECore > $S/logs/uses-path.tsv 2> $S/logs/uses-path.err; echo "path $?" ) &
( export LIB=$R/wt/chk2-tw WORK=$R/wt/chk2-comp-work DB=$R/wt/chk2-comp-depot JT=$R/wt/ops-julia2 LOGS=$S/logs; source $R/experiments/implementation/comp/common.sh; arm typed; S0=$S; S=$R/experiments/implementation/surf
  $J --project=$PROJ $S/uses.jl RingBuffers SortedMaps Numerics Uncertain TextTables Lab > $S/logs/uses-comp.tsv 2> $S/logs/uses-comp.err; echo "comp $?" ) &
wait
