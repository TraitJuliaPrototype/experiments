#!/bin/bash
# routes.sh <seed> [files] [programs a file]: the review's random programs (../mem/review/routes.jl), many to a binary, each against its session; logs/routes<seed>-<side>.log (SKIP: the routes that a build refuses, as the review's seeds 2 and 3)
source "$(dirname "$0")/env.sh"; s=$1; export SKIP=${SKIP:-atexc,gensplat,meth,upsilon,while_,unionmem,index}; N=${2:-16}; P=${3:-30}; D=$(mktemp -d); O=$ME/logs/routes$s-$SIDE.log
{ head_of; $J --startup-file=no $M/review/routes.jl $D $s $P $N; BLOCKS=1 $J --startup-file=no --project=$TWP $M/trim.jl $D/*.jl; } > $O.all 2>&1
{ head -1 $O.all; grep "refused\|PROGRAMS\|ERROR\|NOTREAD" $O.all | cut -c1-400; echo "SUM files accepted $(grep -c accepted $O.all) of $N, runs compared $(grep -c PROGRAMS $O.all) of $((2*N)), runs with a difference $(grep PROGRAMS $O.all | grep -vc 'DIFFER 0 ')"; } > $O; rm -rf $D $O.all; echo DONE >> $O
