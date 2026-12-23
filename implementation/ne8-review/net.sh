#!/bin/bash
# ne8-review (E-763, finding 372): the gates of rule 19's second net with the present check and with the engine.
#     tools-local/onnode.sh -c 4 -m 24G -- bash <this> <label>
for st in off on; do export SETTING=$st; source "$(dirname "$0")/common.sh"; export TW_ROOT=$R
  for g in n93_added_behaviour_checked n95_abstract_residual n96_tested_type_net; do
    # (the gates' own processes set their load path: the preference is stacked there, in a copy of the gate)
    G=$DB/net-$1-$st-$g.jl; { [ $st = on ] && sed "s#\[envdir, \"@stdlib\"\]#[envdir, \"$H/prefs-on\", \"@stdlib\"]#" $H/../gates/$g.jl || cat $H/../gates/$g.jl; } > $G
    L=$H/logs/net-$1-$st-$g.log; header > $L; timeout 1500 $J --project=$LIB $G >> $L 2>&1; echo "$g setting $st exit $? | $(grep -m2 'ERROR\|: OK' $L | cut -c1-250)"
  done; done | tee $(dirname "$0")/logs/net-$1.log
