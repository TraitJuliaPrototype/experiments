#!/bin/bash
# the programs `table` and `ode` run with the ports as they are and with the fixes of point 3: is the output the same?   logs/fix/run.log   (after fix.sh; -c 4 -t 0:20:00)
export O=/p/tmp/$USER/tw/one; A=$(cd "$(dirname "$0")" && pwd); mkdir -p $O/tmp/run
printf "hour,site,conc\n0.5,A,1.5\n1.5,,2.5\n2.5,B,\n3.5,A,4.0\n" > $O/tmp/run/in.csv      # (an empty cell in a column of text and in one of numbers)
one() { ( source $A/common.sh; cd $ROOT/work; for a in table ode; do VERIFY=0 $J --project=$ROOT/work $ROOT/experiments/implementation/w135/apps/$a.jl $O/tmp/run/in.csv > $O/tmp/run/$a.$1 2> $O/tmp/run/$a.$1.err; echo "$a $1: exit $?, $(wc -l < $O/tmp/run/$a.$1) lines"; done ); }
{ date -Is; one before; ROOT=$O/fixroot DSET=fix one after; for a in table ode; do cmp $O/tmp/run/$a.before $O/tmp/run/$a.after && echo "$a: the same output"; done; cat $O/tmp/run/table.after; } > $A/logs/fix/run.log 2>&1
