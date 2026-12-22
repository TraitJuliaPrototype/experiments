#!/bin/bash
# Question 1's reduced cases, three arms (E-730): tools-local/onnode.sh -c 4 -t 30:00 -m 24G -- bash wt/ne8l-exp/implementation/ne8-locate/q1.sh <label>
source "$(dirname "$0")/common.sh"
$J --project=$LIB -e 'using TraitWorld'
for a in none count getprop constprop; do
  { header; FTA2_TRIAL=$a nice -n 10 $J --project=$LIB $H/q1.jl; echo "exit $?"; } 2>&1 | filt > $H/logs/q1-$a-$1.log
done
