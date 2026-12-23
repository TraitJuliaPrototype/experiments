#!/bin/bash
# the end state of a piece with the present tier: the check with the tier, with today's surface, what the library says at load, the tests, the members; side by side
#     tools-local/onnode.sh -c 16 -m 80G -t 1:00:00 -- bash wt/arch2-exp/implementation/arch2/end.sh <piece> <modules> <label> [the plain layer's module]
set -e; cd "$(dirname "$0")"; p=$1 m=$2 l=$p-$3 i=$2${4:+,$4}; export TL=3400
bash one.sh check.jl $l $p ../tier.jl,trait.jl $m &
TIER=off bash one.sh check.jl $l-off $p ../tier.jl,trait.jl $m &
bash one.sh said.jl $l $p ../tier.jl,trait.jl &
{ SETTING=off bash one.sh instances.jl $l $p ../tier.jl,trait.jl,plain.jl $i $p/instances-$3.txt; TAIL=1 bash one.sh members.jl $l $p ../tier.jl,trait.jl,plain.jl $i $p/instances-$3.txt; } &
wait
