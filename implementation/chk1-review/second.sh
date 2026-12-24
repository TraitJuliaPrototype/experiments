#!/bin/bash
# chk1-review: ne9's cases (../ne9/second.jl, 637's family among them) on the stage and with the rule `names`.    tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this>
HR=$(cd "$(dirname "$0")" && pwd); cd $HR
for L in chk1-snap $HR/../../../chk1r-work/alt-names; do ( export LIB=$L; source ./common.sh; cd ../ne9
  { header; timeout 2000 $J --project=$LIB ../ne9-review/harness.jl second.jl; echo "exit $?"; } > $HR/logs/second-$(basename $L).log 2>&1 ) & done; wait
grep -H "WRONG\|false ref\|ERROR\|^total\|^exit" logs/second-*.log | sed 's#.*/##' | cut -c1-330
