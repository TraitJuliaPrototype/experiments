#!/bin/bash
# ne8: the gates that fail in the oracles on this julia tree, one after another, on a library of choice: the control that
# tells a gate the julia tree lacks the fix for from one this stage breaks.
#     LIB=wt/ne7-tw tools-local/onnode.sh -c 4 -t 2:00:00 -m 32G -- bash wt/ne8-exp/implementation/ne8/gatesctl.sh <label> <gate>…
export SETTING=off; [ -n "${LIB:-}" ] && LIB=$(cd "$LIB" && pwd)
source "$(dirname "$0")/common.sh"
label=$1; shift; export TW_ROOT=$R
{ header
  for g in "$@"; do
    timeout 1800 nice -n 10 $J --project=$LIB $H/../gates/$g < /dev/null > $H/logs/gatesctl-$label-$g.log 2>&1
    echo "$g exit $? | $(grep -m1 'ERROR\|: OK' $H/logs/gatesctl-$label-$g.log | cut -c1-300)"
  done; } 2>&1 | tee $H/logs/gatesctl-$label.log
