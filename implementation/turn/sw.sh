#!/bin/bash
# a script of the stage before (../switch: kept, list, rows) on this stage's trees; its logs here.     tools-local/onnode.sh … -- bash <this> <kept|list|rows> [its arguments]
H0=$(cd "$(dirname "$0")" && pwd); S=$H0/../switch; n=$1; shift; t=$(mktemp -p $S .$n-XXXX.sh); touch $t.0
sed "s#source \"\$(dirname \"\$0\")/common.sh\"#source $H0/common.sh; AH=$(cd $S && pwd)#" $S/$n.sh > $t; bash $t "$@"; rm -f $t
find $S/logs -type f -newer $t.0 -exec mv -t $H0/logs {} +; rm -f $t.0
