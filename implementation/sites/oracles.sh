#!/bin/bash
# the nine oracles on the stage's julia, side by side, each group with a depot of its own.   bash <this> [label]   (from the login node; restartable)
# `record` has its own depot, apart from `scan`: where the depot already holds the library's image it reads about 110,000 calls of 295,000 and still says "all known". So its count is checked here.
# The reference is oracle-runs/cmem (julia c45688476e, TraitWorld a73e8a0).
R=/p/projects/coen/julia-trait-bound; l=${1:-sites}; cd $R/wt/sites-root; n=0
for g in "corpus" "gates" "lib suites" "mbuilds" "base scan" "record" "sagc"; do n=$((n + 1)); d=${g%% *}
  ( LIB=TraitWorld DEPOT=wt/sites-orc-depot-$l-$d CORES=${CORES:-10} MEM=${MEM:-60G} TIME=6:00:00 bash experiments/tools/oracles/oracles.sh wt/sites-julia $l $g > $R/wt/sites-tmp/orc-$l-$d.out 2>&1 ) & done; wait
O=$R/wt/sites-exp/implementation/oracle-runs; r=$(grep -oE 'read[ =:]*[0-9]+|[0-9]+ read' $O/$l/record.counts | grep -oE '[0-9]+' | head -1); echo "record read ${r:-?} calls"; [ "${r:-0}" -ge 280000 ] || echo "RECORD IS NOT WHOLE: run it again with a new depot"
for f in $O/cmem/*.fails $R/wt/cycle-exp/implementation/oracle-runs/cmem/*.fails; do [ -f $f ] && b=$(basename $f) && echo "$b: new $(comm -13 <(sort $f) <(sort $O/$l/$b) | wc -l), gone $(comm -23 <(sort $f) <(sort $O/$l/$b) | wc -l)"; done
