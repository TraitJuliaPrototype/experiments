#!/bin/bash
# commit, then a round:  go.sh <piece> <n> <modules> <message>
cd "$(dirname "$0")"; R=$(cd ../../../.. && pwd)
git add . && git commit -qm "arch2: $1 round $2: $4

Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"
cd $R; tools-local/onnode.sh -c 8 -m 40G -t 30:00 -- bash wt/arch2-exp/implementation/arch2/round.sh $1 $2 $3 2>&1 | grep "Summary\|^[A-Z][A-Za-z ]* *|\|DECLERR\|LOADERR\|rror" | cut -c1-300
