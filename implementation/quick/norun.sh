#!/bin/bash
# norun.sh: the user's image made without running the program: `precompile(main, …)` alone; what a run then still compiles
source $(dirname $0)/env.sh; bash $Q/prep.sh > /dev/null 2>&1; D=$W/proj; export SAMPLE=$W/visit1.csv; cd $W
{ hostname; cut -d' ' -f1-3 /proc/loadavg
pc='t=time_ns(); Base.compilecache(Base.identify_package("Decay"), devnull, devnull); print("image written in ", round((time_ns()-t)/1e9; digits=2), " s")'
for arm in A B; do JJ=$J; [ $arm = B ] && JJ="$J -J $W/b/pk.so"
 for w in yes no; do export NOWORK=; [ $w = no ] && export NOWORK=1
  sed -i '$ a # edit '$RANDOM $D/Decay/src/Decay.jl; for k in 1 2; do sed -i '$ a # edit '$RANDOM $D/Decay/src/Decay.jl; t=$(now); $JJ --project=$D -e "$pc"; echo ", whole command $(el $t) s"; done
  for f in visit2 none wrong visit2; do t=$(now); $JJ --project=$D --trace-compile=$W/tmp/nr-$arm-$w-$f.jl -e 'using Decay; exit(Decay.main(ARGS))' $f.csv > /dev/null 2>&1; echo "way $arm, program run at the build: $w; $f: exit $?, $(el $t) s, compiled at run time: $(cat $W/tmp/nr-$arm-$w-$f.jl 2>/dev/null | grep -c precompile)"; done
 done; done; cut -c1-200 $W/tmp/nr-B-no-visit2.jl | head -40; } 2>&1 | tee $Q/logs/norun.log
