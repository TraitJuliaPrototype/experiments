#!/bin/bash
# part 1 (finding 1020): the compiler's instances that the library's load ends (../switch/split322.jl), and the first inference from the latest world and from the
# compiler's (../ne-review/worlds.jl), three runs by turns; engine off, engine on, and on where the stage began: logs/load.log
#     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/load.log
arm() { export STAGE=$1 ENGINE=$2; source $H0/common.sh; }
{ for a in "switch on" "turn off" "turn on"; do ( arm $a; header; $J --project=$LIB -e 'using TraitWorld' 2>&1 | tail -n 3; echo "== $a"; $J --project=$LIB $H0/../switch/split322.jl 2>&1 | cut -c1-260 ); done
  for i in 1 2 3; do for a in "switch on" "turn off" "turn on"; do ( arm $a; echo "== run $i, $a"
    for w in "nolib latest" "lib latest" "lib typeinf"; do $J --project=$LIB $I/ne-review/worlds.jl $w 2>&1 | grep "^worlds"; done ); done; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o 2>&1; cat $o
