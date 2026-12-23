#!/bin/bash
# Gates and the library's tests on `next`:   gates.sh <base|fix> <gate>... (a name of ../gates, or lib)     logs: logs/<gate>-<build>.log
source "$(dirname "$0")/env.sh"; b=$1; use $b; shift
one() { local L=$H/logs/$1-$b${TAG:-}.log; { head_ $b; timeout 1700 $J --startup-file=no --project=$LIB $H/../gates/$1.jl 2>&1; echo "exit $?"; } > $L; echo "$1 $(tail -1 $L)"; }
$J --startup-file=no --project=$LIB -e 'using TraitWorld'
for g in "$@"; do
  if [ $g = lib ]; then L=$H/logs/lib-$b${TAG:-}.log; mkdir -p $H/out/lib-$b; head_ $b > $L
    export J LIB H b; t() { timeout 1500 $J --startup-file=no --project=$LIB -e "Base.include(Module(Symbol(splitext(\"$1\")[1])), joinpath(\"$LIB\", \"test\", \"$1\"))" > $H/out/lib-$b/$1.log 2>&1; echo "$1 exit $?"; }; export -f t
    grep -oE '"[a-z_]+\.jl"' $LIB/test/runtests.jl | tr -d '"' | xargs -P 6 -L 1 bash -c 't "$@"' _ | sort >> $L
    echo "passed $(grep -c 'exit 0' $L), failed $(grep -c 'exit [1-9]' $L)" >> $L; tail -1 $L
  else one $g & fi
done; wait
