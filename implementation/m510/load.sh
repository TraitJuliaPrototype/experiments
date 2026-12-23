#!/bin/bash
# m510 (E-884): what the walk does more at a load: the instructions of a process that loads the package from its image, without
# the change (m440r-julia2) and with it, the trees side by side; the form of ../m368/load495.sh (E-828).    load.sh
# In a second part, one session: the time of a declaration with everything loaded.
source "$(dirname "$0")/common.sh"
one() { local n=$1 t=$R/wt/$2 L=$H/logs/load-$1.log p D; D=$(tmpd)
  export JULIA_DEPOT_PATH=$R/wt/m510-depot/$2:$R/.julia-depot: JULIA_NUM_THREADS=1
  JT=$t; ARM=$2; echo "# load $n, perf stat -r 5, one thread; $(header)" > $L
  for p in TraitWorld TraitDifferentialEquations; do
    set -- $t/julia -t1 --startup-file=no --project=$([ $p = TraitWorld ] && echo $LIB || echo $R/$p) -e "using $p"
    "$@" > $D/o 2>&1 && "$@" > $D/o 2>&1 || { echo "using $p FAILED $(tail -2 $D/o)" >> $L; continue; }
    perf stat -r 5 -x, -e instructions:u -o $D/ps "$@" > /dev/null 2>&1
    echo "using $p $(grep instr $D/ps | awk -F, '{printf "%.3f G instructions (+- %s)", $1/1e9, $4}')" >> $L
  done
  $t/julia -t1 --startup-file=no --project=$R/TraitDifferentialEquations -e '
    using TraitDifferentialEquations; const TW = Base.loaded_modules[only(k for k in keys(Base.loaded_modules) if k.name == "TraitWorld")]
    eval(:(using .TW: @trait, @implement)); @trait R510; @trait Q510; struct A510 end; struct B510 end; struct G510{T} end
    @implement R510 A510; @implement Q510 G510{T} where {T<:R510}
    s = @elapsed @eval(@implement R510 B510); println("a membership whose set bounds a family: ", round(1e3s, digits = 2), " ms")
    ' >> $L 2>&1
  echo done >> $L; }
one base m440r-julia2 & one fix m510-julia & wait
