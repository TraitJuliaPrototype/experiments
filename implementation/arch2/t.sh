#!/bin/bash
# the original's tests through the plain layer alone (setting off; no round): t.sh <piece> <modules>
SETTING=off TAIL=${TAIL:-60} bash "$(dirname "$0")/one.sh" instances.jl t-$1 $1 ../tier.jl,trait.jl,plain.jl $2 $1/tmp-instances.txt
