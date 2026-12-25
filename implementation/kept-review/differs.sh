#!/bin/bash
# differs.sh [first seed] [files] [programs a file]: generated programs (rounds.jl), built with `--trim=safe` many to a binary; how many print something else than in a session.
# The test for the repair of 952 and 955: the count must be 0. One line a file and argument count, then the sum, each program counted once.
#     tools-local/onnode.sh -c 14 -- env ARM=stage bash <this directory>/differs.sh 1000 12 40
# ARM=stage|base (env.sh) selects the julia; JULIA_TREE and LIBRARY another's; PATCH=951+place lays the review's rules into the compiler
source "$(dirname "$0")/env.sh"; [ -n "$JULIA_TREE" ] && J=$JULIA_TREE/julia; [ -n "$LIBRARY" ] && TWP=$LIBRARY
head_of; F=${1:-1000}; N=${2:-12}; K=${3:-40}; W=$TMPDIR/differs-$$; mkdir -p $W; echo "PATCH=${PATCH:-} seeds $F to $((F + N * K - 1))"
jl $PH/many.jl $W $F $K $N; BLOCKS=1 LIMIT=${LIMIT:-3000} jl $PH/trim.jl $W/m*.jl > $W/out 2>&1; grep "refused\|PROGRAMS\|ERROR" $W/out | cut -c1-${WIDTH:-600}
n=$(grep -c "PROGRAMS" $W/out); [ $n = $((2 * N)) ] || echo "NOT ALL COMPARED: $n of $((2 * N)) runs"
echo "SUM programs $((N * K)), files accepted $(grep -c accepted $W/out) of $N, programs that differ $(grep '^ *PROGRAMS' $W/out | sed 's/.* //' | tr ',' '\n' | grep '^G' | sort -u | wc -l): $(grep '^ *PROGRAMS' $W/out | sed 's/.* //' | tr ',' '\n' | grep '^G' | sort -u | tr '\n' ' ')"; rm -rf $W
