#!/bin/bash
# the cost, `base` against this stage: instructions (user) of loads, of inference and of making packages' images, and the sizes of the images: logs/cost.log.
#   tools-local/onnode.sh -c 4 -m 40G -t 2:00:00 -- bash <this> [another arm instead of base, as turn-julia: `next` a15ed941b3]
H=$(cd "$(dirname "$0")" && pwd); B=${1:-base}; L=$H/logs/cost${LABEL:+-$LABEL}.log; : > $L; export JULIA_NUM_THREADS=1 JULIA_NUM_PRECOMPILE_TASKS=1 DSET=cost; sed -n '/^INF=/p' $H/../edge/cost.sh > /dev/null
eval "$(grep '^INF=\|^SET=' $H/../edge/cost.sh)"; ALL="using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations"
arm() { export A=$1; source $H/common.sh; PJ="$J --project=$WORK"; UP="$J --project=$TMPDIR/work-up-$1"; }
for a in $B late; do ( arm $a; header >> $L; for i in 1 2; do $PJ -e "$ALL"; done > /dev/null 2>&1; C=${JULIA_DEPOT_PATH%%:*}/compiled/v1.13; for p in TraitWorld TraitCSV TraitTables TraitMakie ODECore TraitDifferentialEquations; do echo "$a	the image of $p	$(stat -c %s $C/$p/*.so | sort -n | tail -1 | awk '{printf "%.3f", $1 / 1e6}') MB" >> $L; done
  for s in sys sysfacts; do echo "$a	the image $s	$(stat -c %s $JT/usr/lib/julia/$s.so | awk '{printf "%.3f", $1 / 1e6}') MB" >> $L; done ); done
ins() { n=$1; r=$2; shift 2; perf stat -r $r -x, -e instructions:u -o $TMPDIR/ps-$A "$@" > /dev/null 2>&1; echo "$A	$n	$(grep instr $TMPDIR/ps-$A | awk -F, '{printf "%.3f G (+- %s)", $1/1e9, $4}')" >> $L; }
for a in $B late; do ( arm $a; ins "load TraitWorld" 5 $PJ -e "using TraitWorld"; ins "load all ports" 5 $PJ -e "$ALL"; ins "inference of Base's functions" 5 $PJ -e "$INF"; ins "the same with the ports loaded" 5 $PJ -e "$ALL; $INF"; ins "300 callers of a split, defined and called" 5 $PJ -e "$SET" ); done
# images made anew: each in a new depot
for i in 1 2; do for a in $B late; do ( arm $a; for q in "TraitWorld and its ports|$PJ|$ALL" "CSV and DataFrames|$UP|using CSV, DataFrames" "the same, under all|$UP --compile-by-facts=all|using CSV, DataFrames"; do IFS='|' read n j e <<< "$q"; D=$(mktemp -d -p $TMPDIR pre-XXXX); export JULIA_DEPOT_PATH=$D:$R/wt/ux1-depot-plain:$R/.julia-depot:
  case $n in Trait*) JULIA_DEPOT_PATH=$D:$R/.julia-depot: ;; esac; perf stat -x, -e instructions:u -o $TMPDIR/ps-$A $j -e "$e" > /dev/null 2>&1; echo "$A	images of $n, made	$(grep instr $TMPDIR/ps-$A | awk -F, '{printf "%.3f G", $1/1e9}')	run $i" >> $L
  echo "$A	images of $n, size	$(find $D/compiled -name '*.so' -printf '%s\n' | awk '{s += $1} END {printf "%.3f", s / 1e6}') MB	run $i" >> $L; done ); done; done
awk -F'\t' -v b=$B '{split($3, x, " "); k = $2 "\t" $1; if (!(k in v) || x[1] < v[k]) v[k] = x[1]; n[$2]} END {for (k in n) if (v[k "\t" b] > 0) printf "SUM\t%s\t%s\t%s\t%+.2f %%\n", k, v[k "\t" b], v[k "\tlate"], 100 * (v[k "\tlate"] / v[k "\t" b] - 1)}' $L | sort >> $L; grep SUM $L
