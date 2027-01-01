#!/bin/bash
# Gates by name on an arm, side by side, as the oracle runs them (the stage's root, a whole log each): logs/named-<A><tag>.log, the whole logs in /p/tmp. F: a flag of julia. T: a tag for the log.
#     A=<arm> tools-local/onnode.sh -c 24 -m 90G -t 1:30:00 -- bash <this> [gate …]
source "$(dirname "$0")/common.sh"; export TW_ROOT=$ROOT U=$ROOT/experiments/implementation J LIB A; cd $TW_ROOT
export JULIA_DEPOT_PATH=$S/depot-gates-$A-$(git -C $JT rev-parse --short=7 HEAD):$R/.julia-depot:; export F=${F:-} O=$S/named-$A${T:-}-$(git -C $JT rev-parse --short=10 HEAD); mkdir -p ${JULIA_DEPOT_PATH%%:*} $O
[ $# -gt 0 ] || set -- n41 n45 n49 n241 n297 n298 w155b/gate_d11.jl
one() { case $1 in */*) g=$U/$1 ;; *) g=$(ls $U/gates/$1_*.jl) ;; esac; p=$U; grep -q "^# project: TraitWorld" $g && p=$LIB; grep -q "^$1 .*TraitWorld" $U/gates/stage_gates.txt && p=$LIB
  l=$O/$(basename $g .jl).log; timeout -s KILL 2400 $J $F --project=$p $g ${2:-} > $l 2>&1 < /dev/null; e=$?; echo "$(basename $g .jl): exit $e, $([ $e = 0 ] || grep -a 'ERROR: ' $l | head -1 | cut -c1-240; grep -av '^ *@\|^ *\[\|^Stacktrace\|^ *$' $l | tail -1 | cut -c1-220)"; }
export -f one
{ header; printf '%s\n' "$@" | xargs -P 8 -I{} bash -c 'one {}' | sort; } > $H/logs/named-$A${T:-}.log; cat $H/logs/named-$A${T:-}.log
