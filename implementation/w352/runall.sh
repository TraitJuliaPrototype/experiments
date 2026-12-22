#!/bin/bash
# w352: the probe table, 357's entries and the gates on one julia tree, one after another (one node job).
#     tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/session.sh "$@" > /dev/null; bash $H/p357.sh "$@" > /dev/null; bash $H/gates.sh "$@" > /dev/null
grep -h -E '^#|^PASS|^FAIL' $H/logs/p352-$1.log $H/logs/p357-$1.log $H/logs/gates-$1.log
