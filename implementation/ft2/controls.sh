#!/bin/bash
# FT-2's controls on a compute node (README.md): controls.sh <what> <tag>
#   gates     every gate in force and the stage gates, LIB=wt/ft3-tw, on wt/ft3-julia
#   libtests  the library's test files, each in a process of its own
#   csvdf     csvdf's trimmed build with the library at wt/ft3-tw (env-forks), its images in wt/ft3-depot
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd)
source "$R/env.sh" > /dev/null 2>&1
export JULIA_DEPOT_PATH=$R/wt/ft3-depot:$R/.julia-depot: JULIA_PKG_OFFLINE=true
what=$1; tag=$2
case $what in
  gates) LIB=wt/ft3-tw bash "$R/experiments/implementation/gates/run_all.sh" wt/ft3-julia > "$H/logs/gates-$tag.log" 2>&1 ;;
  libtests) bash "$R/experiments/implementation/ft1/libtests_each.sh" wt/ft3-julia wt/ft3-tw > "$H/logs/libtests-each-$tag.log" 2>&1 ;;
  csvdf)
    export JULIA_NUM_THREADS=1 JULIA_SESSION_STORE=0 JULIA_CLOSED_BUILD_REPORT=1
    NAME=ft2-$tag-csvdf JULIA_TREE=wt/ft3-julia TW=wt/ft3-tw DEPOT=$R/wt/ft3-depot LOGDIR=$H/logs/build OUTDIR=$H/out \
      PKGS="CSV DataFrames" bash "$R/experiments/implementation/w166/build_c.sh" ../../e566/prog/csvdf "$H/env-forks" \
      > "$H/logs/build/ft2-$tag-csvdf.stdout" 2>&1
    echo "exit $?" >> "$H/logs/build/ft2-$tag-csvdf.stdout" ;;
esac
case $what in
  report)    # the library's report and FT-0's audit with the library's stand-in, on TraitTables and ODECore
    J=$R/wt/ft3-julia/julia
    for l in tables:TraitTables.TableCore odecore:ODECore; do
      lab=${l%%:*}; mod=${l#*:}
      nice -n 10 $J --startup-file=no --project="$H/env-$lab" "$H/report.jl" "$lab-$tag" "$mod" > "$H/logs/report-$lab-$tag.log" 2>&1
      echo "report $lab exit $?"
      # FT-0's audit on the same build, with the library's stand-in (lib) and with the tool's own (tool): the control
      for sv in lib tool; do
        FT_LIB_STANDIN=$([ $sv = lib ] && echo 1 || echo 0) TW_TREE=$R/wt/ft3-tw nice -n 10 $J --startup-file=no --project="$H/env-$lab" \
          "$R/experiments/implementation/ft-audit/audit.jl" "$lab-ft2$sv-$tag" "$([ $lab = tables ] && echo TraitTables || echo ODECore)" \
          > "$R/experiments/implementation/ft-audit/logs/audit-$lab-ft2$sv-$tag.log" 2>&1
        echo "audit $lab $sv exit $?"
        A=$R/experiments/implementation/ft-audit/logs
        [ -f "$A/cov-$lab.info" ] && $J --startup-file=no "$R/experiments/implementation/ft-audit/covapply.jl" "$A/audit-$lab-ft2$sv-$tag.tsv" "$A/cov-$lab.info" > /dev/null
      done
    done ;;
esac
case $what in
  quick)     # n82, the surface test, n79 as committed (the working tree's is FT-1b's)
    J=$R/wt/ft3-julia/julia
    nice -n 10 $J --startup-file=no --project=wt/ft3-tw "$R/experiments/implementation/gates/n82_opaque_stand_in.jl" > "$H/logs/n82-$tag.log" 2>&1; echo "n82 exit $?"
    nice -n 10 $J --startup-file=no --project=wt/ft3-tw "$R/experiments/implementation/ft1/one_test_file.jl" wt/ft3-tw/test/surface.jl > "$H/logs/surface-$tag.log" 2>&1; echo "surface exit $?"
    git -C "$R/experiments" show HEAD:implementation/gates/n79_no_method_fails.jl > "$H/n79_committed.jl"
    nice -n 10 $J --startup-file=no --project=wt/ft3-tw "$H/n79_committed.jl" > "$H/logs/n79-committed-$tag.log" 2>&1; echo "n79 (committed) exit $?" ;;
esac
