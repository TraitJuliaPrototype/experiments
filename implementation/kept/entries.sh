#!/bin/bash
# entries.sh: the programs of the ports, asked with what earlier checks left and from nothing, by two processes (sides.jl)
source "$(dirname "$0")/env.sh"; head_of; T=$TMPDIR/entries; rm -rf $T; mkdir -p $T; cd $WORK
for s in keep never; do SIDE=$s ANSWERS=$T/$s $J --startup-file=no --project=$WORK $KH/entries.jl > $T/$s.out 2>&1 & done; wait; paste $T/keep.out $T/never.out; python3 $KH/sides.py $T/keep $T/never
