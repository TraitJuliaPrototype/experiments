#!/bin/bash
# what a user pays, by arms on one node, by turns: the library's load (5 runs), its image, the first check of TableCore, CSVCore, PlotCore and ODECore, and the
# target session (../sch/sessions/target.jl) typed at a real prompt to its second plot. logs/cost-<label>.log
#     ARMS="turn-off turn-on sole-on" [JTT=<julia for turn>] tools-local/onnode.sh -c 4 -m 50G -t 2:00:00 -- bash <this> <label>
H0=$(cd "$(dirname "$0")" && pwd); l=$1; o=$H0/logs/cost-$l.log; export DSET=cost-$l
arm() { export STAGE=${1%-*} ENGINE=${1#*-}; [ $STAGE = turn ] && export JT2=$JTT || unset JT2; source $H0/common.sh; }
P=TraitTables,TraitCSV,TraitMakie,TraitDifferentialEquations
{ for a in $ARMS; do ( arm $a; header; JULIA_NUM_PRECOMPILE_TASKS=4 $J --project=$ROOT/work -e "using $P" 2>&1 | grep "ERROR"
    for f in $DEP0/compiled/v1.*/TraitWorld/*.so $DEP0/compiled/v1.*/TraitWorld/*.ji; do echo "IMAGE $a $(basename $f | sed 's/.*\.//') $(stat -c %s $f)"; done ); done
  for i in 1 2 3 4 5; do for a in $ARMS; do ( arm $a; $J --project=$LIB -e 't = @elapsed @eval using TraitWorld; println("LOAD '$a' ", round(t; digits = 3))' ); done; done
  for i in 1 2; do for m in TableCore CSVCore PlotCore ODECore; do for a in $ARMS; do ( arm $a
    $J --project=$ROOT/work -e "using TraitWorld, $P; const M = (n = :$m; n === :TableCore ? TraitTables.TableCore : n === :CSVCore ? TraitCSV.CSVCore : n === :PlotCore ? TraitMakie.PlotCore : only(m for m in Base.loaded_modules_array() if nameof(m) === n))
      f = isdefined(TraitWorld, :Bounds) ? TraitWorld.check_bounds : M -> check_fully_typed(M; own = true)
      t = @timed Base.invokelatest(f, M); println(\"FIRST $a $m \", round(t.time; digits = 2), \" compiling \", round(t.compile_time; digits = 2))" 2>&1 | grep "^FIRST\|ERROR" ); done; done; done
  for i in 1 2 3; do for a in $ARMS; do ( arm $a; D=$(mktemp -d); mkdir $D/p; cp $H0/../ux1/data/*.csv $D/p; sed '/^#-- 6 another/,$d' $H0/../sch/sessions/target.jl > $D/t.jl; cd $D/p
    python3 $H0/../sch/prompt.py --log $D/out.txt --tsv $D/out.tsv $D/t.jl -- $JT/julia --startup-file=no --banner=no --history-file=no --project=$ROOT/work > /dev/null; sed "s/^/SESSION $a $i /" $D/out.tsv; grep -a "ERROR" $D/out.txt | head -3 ); done; done
  echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o 2>&1
python3 $H0/cost.py $o
