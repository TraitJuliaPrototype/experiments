#!/bin/bash
# E-905 (c), (d): the report's condition over the shapes, then over the library and the ports as they are.
#     tools-local/onnode.sh -c 4 -m 30G -t 0:40:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); R=${TW_ROOT:-/p/projects/coen/julia-trait-bound}
bash $D/one.sh report report.jl fix
for p in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do bash $D/report_all.sh $p $R/$p $p; done
bash $D/report_all.sh forksDataFrames $R/forks/env_forks DataFrames CSV
