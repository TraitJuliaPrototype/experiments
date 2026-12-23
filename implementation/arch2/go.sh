#!/bin/bash
# commit, then a round, then its log short:  go.sh <piece> <n> <modules> <message>
cd "$(dirname "$0")"; D=$PWD; R=$(cd ../../../.. && pwd)
git add -A . && git commit -qm "arch2: $1 round $2: $4

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"
cd $R; tools-local/onnode.sh -c 8 -m 50G -t 45:00 -- bash wt/arch2-exp/implementation/arch2/round.sh $1 $2 $3 2>&1 | grep "Pass" -A2 | cut -c1-200
cd $D; W=${W:-230} python3 -I items.py $1 $2 > tmp-out/i-$1-$2; grep "MODULE\|DECLERR" logs/check-$1-r$2.log | cut -c1-300; grep -v "^PASS" tmp-out/i-$1-$2 | grep -v "NamedTuple{}\|^#" | cut -c1-${W:-230}
grep "SurfaceError" -A8 logs/said-$1-r$2.log | grep "not in" | cut -c1-160
