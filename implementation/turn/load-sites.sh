#!/bin/bash
# part 1 again on stage `sites`' compiler, which does not follow a call at an interpreter of unknown type: the compiler's instances that the library's load ends with the engine
# on, where the engine's interpreter and its methods are the library's (STAGE=sites) and where they are the compiler's (STAGE=turn): logs/load-sites.log
#     tools-local/onnode.sh -c 4 -m 30G -t 1:00:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/load-sites.log
arm() { export STAGE=$1 ENGINE=$2; source $H0/common.sh; }
{ for a in ${ARMS:-"sites on" "sites off" "turn on"}; do a=${a/_/ }; ( arm $a; header; $J --project=$LIB -e 'using TraitWorld' 2>&1 | tail -n 3; echo "== $a"; $J --project=$LIB $H0/../switch/split322.jl 2>&1 | cut -c1-260 ); done
  for i in 1 2 3; do for a in ${ARMS:-"sites on" "sites off" "turn on"}; do a=${a/_/ }; ( arm $a; echo "== run $i, $a"
    for w in "nolib latest" "lib latest" "lib typeinf"; do $J --project=$LIB $I/ne-review/worlds.jl $w 2>&1 | grep "^worlds"; done ); done; done; echo "load after $(cut -d' ' -f1-3 /proc/loadavg)"; } > $o 2>&1; cat $o
