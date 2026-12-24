#!/bin/bash
# rep: the library's image, its load (21 runs by turns, user+system time beside the wall) and the first result, for several libraries.   bash <this> <label> <library…>
l=$1; shift; RH=$(cd "$(dirname "$0")" && pwd)
echo 't = time_ns(); using TraitWorld; println("LOAD ", round((time_ns() - t) / 1e6; digits = 1))' > $RH/../../../rep-tmp/load.jl
{ for L in "$@"; do ( export LIB=$L; source $RH/common.sh; python3 $H/setup.py $WORK $LIB; arm typed; header; $J --project=$PROJ -e 'using Lab' > /dev/null 2>&1; echo "image $L $(stat -c %s $DB/$TAG/compiled/v1.13/TraitWorld/*.so)" ); done
  for i in $(seq 21); do for L in "$@"; do ( export LIB=$L; source $RH/common.sh; arm typed; echo "$L $($J --project=$PROJ $RH/../../../rep-tmp/load.jl)" ); done; done
  for i in 1 2 3; do for L in "$@"; do ( export LIB=$L; source $RH/common.sh; arm typed; echo "$L $($J --project=$PROJ $RH/../comp/ttfx.jl 2>/dev/null)" ); done; done; } > $RH/logs/variants-$l.log
for L in "$@"; do echo "$L $(grep "^image $L" $RH/logs/variants-$l.log); load $(grep "^$L LOAD" $RH/logs/variants-$l.log | awk '{print $3}' | sort -n | awk '{a[NR]=$1} END{print "min " a[1] " quartile " a[int(NR/4)+1] " median " a[int((NR+1)/2)]}'); $(grep "^$L TTFX" $RH/logs/variants-$l.log | head -3 | sed 's/.*first//; s/second.*total/total/; s/entries.*//' | tr '\n\t' '| ')"; done | tee -a $RH/logs/variants-$l.log
