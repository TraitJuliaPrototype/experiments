#!/bin/bash
# finding 1026: sortedit.jl's times by turns, one after another on one node, N times: the stage `switch`'s base, where the stage began, the stage; and a session's first check of row CB86's
# module after it (the second such module): logs/edits.log.     tools-local/onnode.sh -c 4 -m 30G -t 1:30:00 -- bash <this>
H0=$(cd "$(dirname "$0")" && pwd); o=$H0/logs/edits.log
{ for i in $(seq ${N:-3}); do for a in base switch turn; do ( export STAGE=$a ENGINE=on; source $H0/common.sh; [ $i = 1 ] && { header; $J --project=$LIB -e 'using TraitWorld'; }
    echo "== run $i, $a, load $(cut -d' ' -f1 /proc/loadavg)"; $J --project=$LIB $H0/edits.jl 2>&1 | grep -v Info ); done; done; } > $o 2>&1; cat $o
