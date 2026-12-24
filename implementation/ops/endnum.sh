# plain number packages loaded into a plain session, and into one with the library, before and after
R=/p/projects/coen/julia-trait-bound; cd $R
for a in "ftb-julia2 chk1-snap before" "ops-julia2 ops-tw after"; do set -- $a; export JT=$R/wt/$1 LIB=$R/wt/$2 ENVT=ft6/env_demo
  PLAIN="StatsBase OffsetArrays Interpolations CSV DataFrames" bash wt/ops-exp/implementation/ops/ended.sh numbers-$3 FixedPointNumbers IntervalArithmetic Unitful StaticArrays ForwardDiff Distributions TraitWorld
  PLAIN="StatsBase OffsetArrays Interpolations" bash wt/ops-exp/implementation/ops/ended.sh numbers-after-library-$3 TraitWorld FixedPointNumbers IntervalArithmetic Unitful StaticArrays ForwardDiff Distributions
  bash wt/ops-exp/implementation/ops/ended.sh demo-$3 TraitWorld TraitTables TraitCSV TraitDifferentialEquations TraitMakie
done
