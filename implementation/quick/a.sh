#!/bin/bash
# a.sh: way A: the user's code as a package image; the time to write it (first, after an edit), its size, start-up and run
source $(dirname $0)/env.sh; D=$W/proj; export SAMPLE=$W/visit1.csv; cd $W
{ hostname; cut -d' ' -f1-3 /proc/loadavg
$J --project=$D -e 'using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics' 2>&1 | tail -3   # the packages' images: made once
pc='using Pkg; t=time_ns(); Base.compilecache(Base.identify_package("Decay"), devnull, devnull); println("  image written in ", round((time_ns()-t)/1e9; digits=2), " s")'
for o in 2 1 0; do
  sed -i '$ a # edit '$RANDOM $D/Decay/src/Decay.jl
  t=$(now); $J -O$o --project=$D -e "$pc"; echo "-O$o whole command $(el $t) s"
done
for k in 1 2; do sed -i '$ a # edit '$RANDOM $D/Decay/src/Decay.jl; t=$(now); $J --project=$D -e "$pc"; echo "-O2, after an edit, whole command $(el $t) s"; done
ls -la $R/wt/quick-depot/compiled/v1.13/Decay/ | awk '{print $5,$9}' | tail -4
for f in visit2 none visit2 visit2; do rm -f *.png; t=$(now); $J --project=$D --trace-compile=$W/tmp/tc.jl -e 'using Decay; exit(Decay.main(ARGS))' $f.csv; echo "run $f: exit $? $(el $t) s, compiled $(grep -c precompile $W/tmp/tc.jl 2>/dev/null)"; done
t=$(now); $J --project=$D -e 'using Decay'; echo "using Decay alone $(el $t) s"; t=$(now); $J -e '0'; echo "julia alone $(el $t) s"
head -5 $W/tmp/tc.jl | cut -c1-200
} 2>&1 | tee $Q/logs/a.log
