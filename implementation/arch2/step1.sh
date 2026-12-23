#!/bin/bash
# E-944 to E-946, step 1: the three files as they stand: the check, the tests' instances, the closed check at them
cd "$(dirname "$0")"
p() { bash one.sh check.jl asis-$1 $1 asis.jl $2; SETTING=off bash one.sh instances.jl asis-$1 $1 asis.jl $2 $1/instances-asis.txt; bash one.sh members.jl asis-$1 $1 asis.jl $2 $1/instances-asis.txt closed; }
SETTING=on TAIL=1 bash one.sh check.jl warm none /dev/null Base >/dev/null 2>&1
SETTING=off TAIL=1 bash one.sh check.jl warmoff none /dev/null Base >/dev/null 2>&1; rm -f logs/check-warm*
p containers DataStructures & p toml TOMLHost.Printer & p stats Statistics & wait
