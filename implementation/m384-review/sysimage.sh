#!/bin/bash
# E-783: tools-local/onnode.sh -c 16 -t 40:00 -m 48G -- bash wt/m384r-exp/implementation/m384-review/sysimage.sh <julia tree> <label>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$(cd "$1" && pwd); L=$2; J=$JT/usr/bin/julia; O=$R/wt/m384r-depot/sysimg-$L; mkdir -p $O; LIB=$JT/usr/lib
export JULIA_DEPOT_PATH=$O/depot: JULIA_LOAD_PATH="@:@stdlib:$H/pkgs" M384R_HERE=$H JULIA_PKG_PRECOMPILE_AUTO=0
{ echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD)"
  [ -f $O/s.so ] && echo "the image of 21:43 is used" || timeout -s KILL 1500 $J -J $LIB/julia/sys.so --startup-file=no --output-o $O/s.a --output-incremental=no $H/sysimage.jl 2>&1 | cut -c1-240 | tail -20; echo "written: ${PIPESTATUS[0]}"
  [ -f $O/s.so ] || g++ -shared -o $O/s.so -Wl,--whole-archive $O/s.a -Wl,--no-whole-archive -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia -ljulia -ljulia-internal 2>&1 | tail -3
  ls -la $O/s.so | cut -c1-200
  cd $H
  echo "--- the walk"; timeout -s KILL 200 $J -J $O/s.so --startup-file=no -e 'include("../m384/layout.jl"); println("in the image: ", [string(k.name) for k in keys(Base.loaded_modules) if occursin("384", k.name)]); Layout.walk("the system image"); m = only(methods(Main.Rm384x.nohash)); println("Rm384x.nohash: ", length(m.specializations), " places, ", count(!isnothing, m.specializations), " instances")' 2>&1 | cut -c1-240
  export M384R_NONE=1 M384R_SYSIMG=1   # a system image keeps the instances at stand-ins: they are expected
  for c in "stress.jl" "-t8 stress.jl threads" stale.jl; do echo "--- $c, a package image on top"; timeout -s KILL 100 $J -J $O/s.so --startup-file=no $c 2>&1 | cut -c1-220 | head -40; echo "exit ${PIPESTATUS[0]}"; done; } > $H/logs/sysimage-$L.log 2>&1
