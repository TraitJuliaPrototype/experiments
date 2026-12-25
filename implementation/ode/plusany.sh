#!/bin/bash
# Finding 929: a passed verdict that a plain package's `+(::Any, ::Own)` ends (probes/plusany.jl), both arms: logs/plusany.log
#     tools-local/onnode.sh -c 2 -m 20G -t 30:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); o=$D/logs/plusany.log; : > $o
for ARM in base stage; do for WHICH in plus div none; do ( export ARM WHICH ENGINE=on; source $D/common.sh; [ $WHICH = plus ] && header >> $o; echo "== $ARM $WHICH" >> $o
  JULIA_LOAD_PATH="@:$I/ne10/prefs-on:@stdlib" $J --project=$LIB $AH/probes/plusany.jl 2>&1 | grep "^[PRO]$\|^after\|^   [a-z]" | cut -c1-400 >> $o ); done; done; grep -c "notyet" $o
