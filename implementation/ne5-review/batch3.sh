#!/bin/bash
# The review's third batch (julia ne3, the stage's): R7C; R7B's verdict read; question 6's image path.
H=$(cd "$(dirname "$0")" && pwd)
bash $H/rows.sh r3 r7c
SETTING=off bash $H/rows.sh present-r2 r7c
source $H/common.sh; { header; $J --project=$LIB $H/diag_r7b.jl; } 2>&1 | filt > $H/logs/diag-r7b.log; cat $H/logs/diag-r7b.log
bash $H/notyet.sh r1
