#!/bin/bash
# part 1b, point 1: every suite with the walker, a process each; logs/walk/<suite>/*.walk.<pid> and <suite>.log.   tools-local/onnode.sh -c 40 -m 200G -t 1:30:00 -- <this> [ports|comp|lib|session …]
A=$(cd "$(dirname "$0")" && pwd); W=$A/walk.jl; R=/p/projects/coen/julia-trait-bound; O=/p/tmp/$USER/tw/one; Q=$O/root2; X=$Q/experiments/implementation
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$O/tmp JULIA_SESSION_STORE=0 TW_ROOT=$Q L=$A/logs/${WALK:-walk} JT=$R/wt/${JTREE:-own-julia}; mkdir -p $TMPDIR $L
export JULIA_DEPOT_PATH=$O/depot2:$R/.julia-depot:; J="$JT/julia --startup-file=no"
head_() { echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), $(for r in TraitWorld TraitTables TraitCSV TraitMakie TraitDifferentialEquations; do echo -n "$r $(cat $Q/$r/.head) "; done), experiments $(cat $Q/.experiments)"; }
w() { mkdir -p $L/$1; rm -f $L/$1/$2.walk.*; export WALK_OUT=$L/$1/$2.walk; }      # <suite> <name>
[ -d $O/depot2/compiled ] || JULIA_NUM_PRECOMPILE_TASKS=16 $J --project=$Q/work -e 'using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations' > $L/pre.log 2>&1
s_ports() {
  for p in TraitTables TraitCSV TraitMakie; do ( w ports $p; cd $Q/$p; { head_; $J --project=$Q/$p -e "using Pkg; Pkg.test(; julia_args = \`-L $A/walk.jl --check-bounds=auto\`)"; echo "exit $?"; } > $L/ports/$p.log 2>&1 ) & done
  ( w ports TDE; cd $Q/TraitDifferentialEquations/test; { head_; $J --project=$Q/TraitDifferentialEquations -L $A/walk.jl runtests.jl; echo "exit $?"; } > $L/ports/TDE.log 2>&1 ) & wait; }
s_comp() { mkdir -p $L/comp; export LIB=$Q/TraitWorld WORK=$O/comp-work2 DB=$O/comp-depot2 LOGS=$O/tmp/comp2; source $X/comp/common.sh; python3 -I $X/comp/setup.py $WORK $LIB; arm typed
  $J --project=$PROJ -e "Base.Precompilation.precompilepkgs()" > $L/comp/pre.log 2>&1
  for p in Uncertain RingBuffers SortedMaps Numerics TextTables; do t=$X/comp/typed/$p/test/runtests.jl; [ -f $t ] || t=$X/comp/plain/$p/test/runtests.jl
    ( w comp $p; { head_; $J --project=$PROJ -L $W $t; echo "exit $?"; } > $L/comp/$p.log 2>&1 ) & done
  for p in pairs prog; do ( w comp $p; { head_; $J --project=$PROJ -L $W $X/comp/plain/$p.jl; echo "exit $?"; } > $L/comp/$p.log 2>&1 ) & done; wait; }
lib1() { mkdir -p $L/lib; WALK_OUT=$L/lib/$1.walk; rm -f $WALK_OUT.*; export WALK_OUT; { $JT/julia --startup-file=no --project=$2 -L $3/walk.jl -e "Base.include(Module(Symbol(splitext(\"$1\")[1])), joinpath(\"$2\", \"test\", \"$1\"))"; echo "exit $?"; } > $L/lib/$1.log 2>&1; }; export -f lib1
s_lib() { grep -oE '"[a-z_]+\.jl"' $Q/TraitWorld/test/runtests.jl | tr -d '"' | xargs -P 12 -I{} timeout 2400 bash -c "lib1 {} $Q/TraitWorld $A"; }
s_session() { T=$(mktemp -d); cp $Q/work/*.csv $T; cd $T
  ( w session target; { head_; $J --project=$Q/work -L $A/walk.jl $A/walk_session.jl $X/sch/sessions/target.jl "7 the binary"; echo "exit $?"; } > $L/session/target.log 2>&1 ) &
  ( w session steps; { head_; $J --project=$Q/work -L $A/walk.jl $A/walk_session.jl $A/steps.jl; echo "exit $?"; } > $L/session/steps.log 2>&1 ) & wait; rm -rf $T; }
for s in ${@:-ports comp lib session}; do ( s_$s ) & done; wait; grep -H '^exit\|^ERROR' $L/*/*.log | sed "s|$L/||"
