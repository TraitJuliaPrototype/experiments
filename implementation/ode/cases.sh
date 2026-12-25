#!/bin/bash
# The open findings' cases (cases.jl), a process for each: logs/cases-<arm>.log
#     tools-local/onnode.sh -c 8 -m 60G -t 30:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd)
for ARM in ${ARMS:-stage base}; do ( export ARM ENGINE=on; source $D/common.sh; o=$AH/logs/cases-$ARM.log; header > $o; export JULIA_LOAD_PATH="@:$I/ne10/prefs-on:@stdlib"
  $J --project=$LIB -e 'using TraitWorld' > /dev/null 2>&1; T=$(mktemp -d $W/ode-tmp/cs.XXXX)
  seq 1 5 | xargs -P 4 -I{} bash -c "timeout 900 $J --project=$LIB $AH/cases.jl {} > $T/{} 2>&1 || echo '   stopped, exit '\$? >> $T/{}"
  cat $T/* | grep "^CASE\|^   [a-z]" | cut -c1-900 >> $o; rm -rf $T ) & done; wait; cat $D/logs/cases-stage.log
