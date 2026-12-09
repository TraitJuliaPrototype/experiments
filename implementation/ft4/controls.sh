#!/bin/bash
# FT-4's controls and runs on a compute node (README.md): controls.sh <what> <tag>
#   quick     n83, n84, n85, n82, n81, n79, n80 on wt/ft1-julia with the library at wt/ft1-tw
#   gates     every gate in force and the stage gates, LIB=wt/ft1-tw, on wt/ft1-julia
#   libtests  the library's test files, each in a process of its own
#   csvdf     csvdf's trimmed build with the library at wt/ft1-tw (env-forks), its images in wt/ft4-depot
#   report    the library's report (check_fully_typed) and FT-0's audit on TraitTables' TableCore and ODECore
#   x5        X-5: what the package check costs (x5.jl)
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
ulimit -c 0     # no core dumps in the workspace (the coordinator, 2026-12-09)
export JULIA_DEPOT_PATH=$R/wt/ft4-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
J=$R/wt/ft1-julia/julia
what=$1; tag=$2
mkdir -p "$H/logs/build"
case $what in
  quick)
    for g in n83_package_check n84_package_composes n85_check_leaves_nothing n82_opaque_stand_in n81_declared_signature n79_no_method_fails n80_open_set_checked; do
      t0=$(date +%s)
      nice -n 10 $J --startup-file=no --project=$R/wt/ft1-tw "$R/experiments/implementation/gates/$g.jl" > "$H/logs/$g-$tag.log" 2>&1
      echo "$g exit $? ($(( $(date +%s) - t0 )) s)"
    done ;;
  gates) LIB=wt/ft1-tw bash "$R/experiments/implementation/gates/run_all.sh" wt/ft1-julia > "$H/logs/gates-$tag.log" 2>&1; echo "gates exit $?" ;;
  libtests) bash "$R/experiments/implementation/ft1/libtests_each.sh" wt/ft1-julia wt/ft1-tw > "$H/logs/libtests-each-$tag.log" 2>&1; echo "libtests done" ;;
  csvdf)
    export JULIA_NUM_THREADS=1 JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
    NAME=ft4-$tag-csvdf JULIA_TREE=wt/ft1-julia TW=wt/ft1-tw DEPOT=$R/wt/ft4-depot LOGDIR=$H/logs/build OUTDIR=$H/out \
      PKGS="CSV DataFrames" bash "$R/experiments/implementation/w166/build_c.sh" ../../e566/prog/csvdf "$H/env-forks" \
      > "$H/logs/build/ft4-$tag-csvdf.stdout" 2>&1
    echo "exit $?" >> "$H/logs/build/ft4-$tag-csvdf.stdout"; tail -3 "$H/logs/build/ft4-$tag-csvdf.stdout" ;;
  report)
    for l in tables:TraitTables.TableCore odecore:ODECore; do
      lab=${l%%:*}; mod=${l#*:}
      nice -n 10 $J --startup-file=no --project="$H/env-$lab" "$R/experiments/implementation/ft2/report.jl" "$lab-ft4-$tag" "$mod" > "$H/logs/report-$lab-$tag.log" 2>&1
      echo "report $lab exit $?"
      mv "$R/experiments/implementation/ft2/logs/report-$lab-ft4-$tag.txt" "$H/logs/" 2>/dev/null
      FT_LIB_STANDIN=1 TW_TREE=$R/wt/ft1-tw nice -n 10 $J --startup-file=no --project="$H/env-$lab" \
        "$R/experiments/implementation/ft-audit/audit.jl" "$lab-ft4-$tag" "$([ $lab = tables ] && echo TraitTables || echo ODECore)" \
        > "$R/experiments/implementation/ft-audit/logs/audit-$lab-ft4-$tag.log" 2>&1
      echo "audit $lab exit $?"
    done ;;
  x5)
    for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
      IFS=: read lab pkg mod <<< "$l"
      nice -n 10 $J --startup-file=no --project="$H/env-$lab" "$H/x5.jl" "$pkg" "$mod" "$lab-$tag" > "$H/logs/x5-$lab-$tag.log" 2>&1
      echo "x5 $lab exit $?"
    done ;;
esac
