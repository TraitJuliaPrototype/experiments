#!/bin/bash
# The review's first batch: R7/R7B; the predicate control on R1 to R3; the tripwire's controls (the table removed; the
# entry off) on corpus rows refused by the table; the present check on the review's rows.
#     tools-local/onnode.sh -c 4 -t 1:30:00 -m 24G -- bash wt/ne5r-exp/implementation/ne5-review/batch1.sh
H=$(cd "$(dirname "$0")" && pwd)
bash $H/rows.sh r2 r7
RUNNER=$H/ctl_holds.jl bash $H/rows.sh ctlholds-r1 r1 r2 r3
RUNNER=$H/ctl_table.jl ROWS=$H/../must-refuse/rows bash $H/rows.sh ctltable-r1 e_ q10 q27 q19 e5e1 a3 q18 r1_
FTA2_CONTROL=entry ROWS=$H/../must-refuse/rows bash $H/rows.sh ctlentry-r1 e_ q10 q27 q19 e5e1 a3 q18 r1_
SETTING=off bash $H/rows.sh present-r1
