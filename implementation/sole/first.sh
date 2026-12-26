#!/bin/bash
# the first check of a module in a session, a process each, one after another: its time, its compile time and what Julia compiled in it. logs/first[-turn].log
#     [STAGE=turn] [MODS=..] tools-local/onnode.sh -c 4 -m 40G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$AH/logs/first-$STAGE.log; T=$(mktemp -d); P=TraitTables,TraitCSV,TraitMakie,TraitDifferentialEquations
JULIA_NUM_PRECOMPILE_TASKS=4 $J --project=$ROOT/work -e "using $P" > $T/pre 2>&1
{ header; for i in 1 2; do for m in ${MODS:-TableCore CSVCore PlotCore ODECore}; do
  $J --project=$ROOT/work --trace-compile=$T/tr --trace-compile-timing -e "using TraitWorld, $P; const M = $m = (n = :$m; n === :TableCore ? TraitTables.TableCore : n === :CSVCore ? TraitCSV.CSVCore : n === :PlotCore ? TraitMakie.PlotCore : only(m for m in Base.loaded_modules_array() if nameof(m) === n))
     mark() = (println(stderr); 0); open(io -> println(io, \"## check\"), \"$T/tr\", \"a\"); t = @timed Base.invokelatest(check_bounds, M); println(\"FIRST\\t$m\\t\", round(t.time; digits = 2), \" s, compiling \", round(t.compile_time; digits = 2), \", asked \", isdefined(TraitWorld.Bounds, :ASKED) ? TraitWorld.Bounds.ASKED[] : 0)
     Base.invokelatest(TraitWorld.Bounds.reset!); empty!(TraitWorld.Bounds.JRT); t = @timed Base.invokelatest(check_bounds, M); println(\"WARM\\t$m\\t\", round(t.time; digits = 2), \" s, compiling \", round(t.compile_time; digits = 2))" 2>&1
  [ $i = 1 ] && { sed -n '/^## check/,$p' $T/tr | grep -v '^##' | sed 's/^#= *//' | sort -rn | head -${TOP:-14} | cut -c1-260; }; rm -f $T/tr; done; done; } > $o; cat $o; rm -rf $T
