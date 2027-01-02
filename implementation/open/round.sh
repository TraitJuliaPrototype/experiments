#!/bin/bash
# one arm (A=merged, the heads before; A=open): passes.sh, programs.sh, the model's hand cases      tools-local/onnode.sh -c 24 -m 100G -t 1:30:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); export A=${A:-open}; source $H/common.sh; export LOGDIR=$H/logs/passes-$A
OUT=$LOGDIR bash $H/passes.sh & bash $H/programs.sh & bash $H/formal.sh differ & wait
