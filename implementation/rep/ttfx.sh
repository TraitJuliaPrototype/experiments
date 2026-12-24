#!/bin/bash
# rep: the first result (5 runs) and the library's load alone (11 runs), the two libraries by turns.   tools-local/onnode.sh -c 2 -m 20G -t 40:00 -- bash <this> <label>
l=$1; RH=$(cd "$(dirname "$0")" && pwd)
one() { ( export LIB=$1; source $RH/common.sh; arm typed; [ "${3:-}" = quiet ] && export QUIET=1; echo "$1${3:+-$3}	$($J --project=$PROJ $2 2>/dev/null | grep -a 'TTFX\|LOAD')" ); }
cat > ${REPTMP:-$RH/../../../rep-tmp}/load.jl <<'J'
t = time_ns(); using TraitWorld; println("LOAD ", round((time_ns() - t) / 1e6; digits = 1), " ms")
J
{ for L in chk2-tw rep-tw; do ( export LIB=$L; source $RH/common.sh; python3 $H/setup.py $WORK $LIB; arm typed; header; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1; for f in $DB/$TAG/compiled/v1.13/TraitWorld/*.so; do echo "image $(stat -c %s $f) $(basename $f)"; done ); done
  for i in 1 2 3 4 5; do for L in chk2-tw rep-tw; do one $L $RH/../comp/ttfx.jl; one $L $RH/../comp/ttfx.jl quiet; done; done
  for i in $(seq 11); do for L in chk2-tw rep-tw; do one $L ${REPTMP:-$RH/../../../rep-tmp}/load.jl; done; done; } > $RH/logs/ttfx-$l.log
grep -v LOAD $RH/logs/ttfx-$l.log | sort | cut -c1-200; for L in chk2-tw rep-tw; do echo "$L load: $(grep "^$L.*LOAD" $RH/logs/ttfx-$l.log | awk '{print $3}' | sort -n | tr '\n' ' ')"; done
