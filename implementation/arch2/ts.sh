#!/bin/bash
# t.sh on a node, short:  ts.sh <piece> <modules>
cd "$(dirname "$0")"; R=$(cd ../../../.. && pwd); cd $R; tools-local/onnode.sh -c 4 -m 24G -t 10:00 -- bash wt/arch2-exp/implementation/arch2/t.sh $1 $2 >/dev/null 2>&1
grep "TESTS\|LOADERR\|rror\|^Statistics core\|^TOML\|Test Failed\|Evaluated" $R/wt/arch2-exp/implementation/arch2/logs/instances-t-$1.log | grep -v "copy(d" | cut -c1-300 | sort | uniq -c | head -${N:-30}
