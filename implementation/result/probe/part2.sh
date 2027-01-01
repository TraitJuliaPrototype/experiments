#!/bin/bash
# The second part's checks on the build, side by side, by job: gates, lib (the library's tests), rev (the reviewer's probes and random programs), places (places_random.jl, 20 seeds), rule (q1_rule.jl over the demonstration).
#     tools-local/onnode.sh -c 24 -m 110G -t 1:00:00 -- bash <this> gates|lib|rev|places|rule     logs/part2/
P=$(cd "$(dirname "$0")" && pwd); S=$(dirname $P); export L=$S/logs/part2 U=/p/tmp/$USER/tw/result/rev-$1
case $1 in
gates) ALL=1 PAR=${PAR:-10} LOG=${LOG:-c} bash $P/gates.sh ${G:-n35 n241 n269 n41 n43} > /dev/null; cp $S/logs/gates-result-${LOG:-c}.log $L/gates.log; rm $S/logs/gates-result-${LOG:-c}.log; cat $L/gates.log ;;
lib) source $P/common.sh; L=$S/logs/part2; X=$(mktemp -d); export J ROOT X; $J --project=$ROOT/TraitWorld -e 'using TraitWorld' > /dev/null 2>&1
  t1() { timeout 1500 $J --project=$ROOT/TraitWorld -e "Base.include(Module(Symbol(\"${1%.jl}\")), \"$ROOT/TraitWorld/test/$1\")" > $X/$1.log 2>&1 < /dev/null && echo "pass $1" || { echo "FAIL $1"; grep -a -A6 "Test Failed at\|Error During Test at\|^ERROR" $X/$1.log | head -30; }; }; export -f t1
  { header; grep -oE '"[a-z_]+\.jl"' $ROOT/TraitWorld/test/runtests.jl | tr -d '"' | xargs -P ${PAR:-12} -L 1 bash -c 't1 "$@"' _ | cut -c1-300; } | tee $L/lib.log; rm -rf $X ;;
rev) R2=$S/review/probe; for f in q1_who q5_held q5_typed q3_places q3_later; do A=result bash $R2/run.sh $f.jl > /dev/null 2>&1 & done; wait; N=${N:-14} A=result bash $R2/fuzz.sh ${PROGRAMS:-150}; { head -1 $L/fuzz-result.log; grep '^seed\|OUTSIDE\|^ERROR' $L/fuzz-result.log; } > $L/fuzz.log; rm $L/fuzz-result.log
  sed -i '/^WARNING: Detected\|Julia 1.12 has\|  !!! \|^Hint: Add an\|^To make this/d' $L/q*.log ;;
places) source $P/common.sh; L=$S/logs/part2; X=$(mktemp -d); for s in $(seq ${N:-20}); do $J --project=$ROOT/TraitWorld $P/places_random.jl $s ${PROGRAMS:-40} > $X/$s 2>&1 < /dev/null & done; wait
  { header; for s in $(seq ${N:-20}); do grep '^seed\|^WRONG\|^ERROR' $X/$s || tail -n 3 $X/$s; done; echo "with the wrong model:"; MODEL=isa $J --project=$ROOT/TraitWorld $P/places_random.jl 1 10 2>/dev/null | tail -n 1; } | cut -c1-600 | tee $L/places.log; rm -rf $X ;;
rule) A=result bash $S/review/probe/work.sh q1_rule.jl ;;
esac
