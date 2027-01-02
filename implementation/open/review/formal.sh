#!/bin/bash
# the model against the check at new seeds, from a copy of ../../../formal in scratch (the model's build folder is there):   [A=open] tools-local/onnode.sh -c 24 -t 2:00:00 -- bash <this> <seed> <parts> <programs in a part>
source "$(dirname "$0")/common.sh"; C=$S/formal-src
if ! [ -d $C ]; then cp -r $H/../../../formal $C; ( cd $R && git -C $H rev-parse HEAD > $C/HEAD ); fi
export LIB JT FORMAL_TMP=$S/formal-$A LOGS=$H/logs/formal-$A DETAIL=1; mkdir -p $LOGS; source $C/env.sh
if ! [ -e $C/.lake/build/bin/compare ]; then cd $C && lake build Formal compare 2>&1 | tail -3; fi
bash $C/compare.sh seed$1 $1 $2 $3; x=$?; echo "exit $x"; head -n 60 $LOGS/seed$1.log
