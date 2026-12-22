#!/bin/bash
# ne8-review (E-764): what the library costs, before (ne7, fcf25c3) and with the stage, without the preference and with it:
# the image's size, the load in new processes, alternating.    tools-local/onnode.sh -c 4 -m 24G -- bash <this> <label>
D0=$(cd "$(dirname "$0")" && pwd); W=$(cd "$D0/../../.." && pwd)
{ for st in off on; do for v in ne7 ne8; do ( export SETTING=$st LIB=$W/$v-tw; source $D0/common.sh; header; export JULIA_DEPOT_PATH=$DB/users-$v-$st:$R/.julia-depot:
    $J --project=$LIB -e 'using TraitWorld; '
    echo "$v $st image: $(ls -l $DB/users-$v-$st/compiled/v1.13/TraitWorld/ | awk '/\.(ji|so)$/ {print $5}' | sort -n | tr '\n' ' ')" ); done; done
  for st in off on; do for r in $(seq ${N:-12}); do for v in ne7 ne8; do ( export SETTING=$st LIB=$W/$v-tw; source $D0/common.sh; export JULIA_DEPOT_PATH=$DB/users-$v-$st:$R/.julia-depot:
    $J --project=$LIB -e 't = time_ns(); using TraitWorld; println("load '$st' '$v' ", round((time_ns() - t) / 1e6; digits = 1))' ); done; done; done
} > $D0/logs/users-$1.log 2>&1
grep image $D0/logs/users-$1.log; for st in off on; do for v in ne7 ne8; do echo "$st $v: $(grep "^load $st $v" $D0/logs/users-$1.log | awk '{print $4}' | sort -n | tr '\n' ' ')"; done; done
