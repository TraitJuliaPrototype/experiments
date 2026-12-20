#!/bin/bash
# The review of ne6, first batch (julia wt/ne5r-julia d6bdd51ceb, TraitWorld ne6 6243555): the review of ne5's 15 rows
# as written (../ne5-review/rows, no deviation field); this review's rows; the present check on them; the review's own
# control of the tripwire (the entry reads a PartialStruct by its type alone) on V6 and the corpus's RV1 and E6A2.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne6r-exp/implementation/ne6-review/batch1.sh
H=$(cd "$(dirname "$0")" && pwd)
ROWS=$H/../ne5-review/rows bash $H/rows.sh ne5rows-r1
bash $H/rows.sh r1
SETTING=off bash $H/rows.sh present-r1
RUNNER=$H/ctl_lat.jl bash $H/rows.sh ctllat-r1 v6
RUNNER=$H/ctl_lat.jl ROWS=$H/../must-refuse/rows bash $H/rows.sh ctllat-r2 rv1 e6a2 rs5 q18
