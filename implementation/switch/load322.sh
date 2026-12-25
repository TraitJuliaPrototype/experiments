#!/bin/bash
# open issue 322 counted again, engine on and off: the instances that the library's load ends (../ne3/invload.jl), the first inference from the latest
# world and from the compiler's (../ne-review/worlds.jl), a session's first check (load322.jl). By turns, three runs. logs/load322.log
#     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/load322.log
arm() { export ENGINE=$1; source $H0/common.sh; }
{ for e in off on; do ( arm $e; header; $J --project=$WORK -e 'using TraitTables, TraitDifferentialEquations' 2>&1 | tail -1
    echo "== engine $e"; $J --project=$LIB $I/ne3/invload.jl 2>&1 | cut -c1-260 ); done
  for i in 1 2 3; do for e in off on; do ( arm $e; echo "== run $i, engine $e"
    for w in "nolib latest" "lib latest" "lib typeinf"; do echo -n "$w: "; $J --project=$LIB $I/ne-review/worlds.jl $w 2>&1 | grep "^worlds"; done
    for m in "TraitTables TableCore"; do $J --project=$WORK $H0/load322.jl $m 2>&1 | cut -c1-260; done ); done; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o 2>&1
grep "^==\|instances of\|worlds\|first check" $o | cut -c1-260
