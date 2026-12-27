#!/bin/bash
# The count before the build: every suite with the walker, a process each; logs/walk/<suite>/<name>.walk.<pid> and <name>.log.      tools-local/onnode.sh -c 40 -m 200G -t 2:00:00 -- <this> [ports|comp|lib|session …]
A=$(cd "$(dirname "$0")" && pwd); source $A/../probe/common.sh; W=$A/walk.jl; Q=$ROOT; X=$Q/experiments/implementation; L=${LW:-$U/walk}; mkdir -p $L
w() { mkdir -p $L/$1; rm -f $L/$1/$2.walk.*; export WALK_OUT=$L/$1/$2.walk; }      # <suite> <name>
JULIA_NUM_PRECOMPILE_TASKS=16 $J --project=$Q/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $L/pre.log 2>&1
s_ports() {
  for p in TraitTables TraitCSV TraitMakie; do ( w ports $p; cd $Q/$p; { header; $J --project=$Q/$p -e "using Pkg; Pkg.test(; julia_args = \`-L $W --check-bounds=auto\`)"; echo "exit $?"; } > $L/ports/$p.log 2>&1 ) & done
  ( w ports TDE; cd $Q/TraitDifferentialEquations/test; { header; $J --project=$Q/TraitDifferentialEquations -L $W runtests.jl; echo "exit $?"; } > $L/ports/TDE.log 2>&1 ) & wait; }
s_comp() { mkdir -p $L/comp; export LIB=$Q/TraitWorld WORK=$U/comp-work DB=$U/comp-depot LOGS=$U/tmp/comp; source $X/comp/common.sh; python3 -I $X/comp/setup.py $WORK $LIB; arm typed
  $J --project=$PROJ -e "Base.Precompilation.precompilepkgs()" > $L/comp/pre.log 2>&1
  for p in Uncertain RingBuffers SortedMaps Numerics TextTables; do t=$X/comp/typed/$p/test/runtests.jl; [ -f $t ] || t=$X/comp/plain/$p/test/runtests.jl
    ( w comp $p; { $J --project=$PROJ -L $W $t; echo "exit $?"; } > $L/comp/$p.log 2>&1 ) & done
  for p in pairs prog; do ( w comp $p; { $J --project=$PROJ -L $W $X/comp/plain/$p.jl; echo "exit $?"; } > $L/comp/$p.log 2>&1 ) & done; wait; }
lib1() { mkdir -p $L/lib; export WALK_OUT=$L/lib/$1.walk; rm -f $WALK_OUT.*; { $JT/julia --startup-file=no --project=$2 -L $3/walk.jl -e "Base.include(Module(Symbol(splitext(\"$1\")[1])), joinpath(\"$2\", \"test\", \"$1\"))"; echo "exit $?"; } > $L/lib/$1.log 2>&1; }; export -f lib1; export L
s_lib() { grep -oE '"[a-z_]+\.jl"' $Q/TraitWorld/test/runtests.jl | tr -d '"' | xargs -P 12 -I{} timeout 2400 bash -c "lib1 {} $Q/TraitWorld $A"; }
s_session() { T=$(mktemp -d); cp $Q/work/*.csv $T; cd $T
  ( w session target; { header; $J --project=$Q/work -L $W $A/session.jl $X/sch/sessions/target.jl "7 the binary"; echo "exit $?"; } > $L/session/target.log 2>&1 ) &
  ( w session steps; { header; $J --project=$Q/work -L $W $A/session.jl $A/steps.jl; echo "exit $?"; } > $L/session/steps.log 2>&1 ) & wait; rm -rf $T; }
for s in ${@:-ports comp lib session}; do ( s_$s ) & done; wait; grep -H '^exit\|^ERROR' $L/*/*.log | sed "s|$L/||"
