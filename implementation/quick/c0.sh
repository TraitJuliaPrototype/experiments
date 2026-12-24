#!/bin/bash
# c0.sh: today's build of the program in parts: the check, the build's process, the link; with the build's directory kept
source $(dirname $0)/env.sh; cd $W; D=$W/proj
{ hostname; cut -d' ' -f1-3 /proc/loadavg
cat > $W/tmp/c0.jl <<'P'
include(ENV["DECAY"])
t = time(); r = fully_typed(main, (Vector{String},)); println("check ", round(time()-t; digits=1), " s ", isfullytyped(r))
t = time(); r = fully_typed(main, (Vector{String},)); println("check again ", round(time()-t; digits=2), " s")
const TW = TraitWorld
t = time(); make_executable(main, "decay-trim"; keep = true); println("make_executable ", round(time()-t; digits=1), " s")
P
DECAY=$W/decay.jl $J --project=$D $W/tmp/c0.jl
ls -la decay-trim | awk '{print $5}'; for f in visit2 none visit2; do t=$(now); ./decay-trim $f.csv; echo "run $f: exit $? $(el $t) s"; done
ls -dt $W/tmp/jl_* | head -3; } 2>&1 | tee $Q/logs/c0.log
