#!/bin/bash
# rand.jl on the trees.   onnode.sh -c 16 -m 60G -t 1:00:00 -- bash <this> <seeds per job> <jobs per arm> <out>
set -e; source "$(dirname "$0")/common.sh"; S=$1; N=$2; o=$W/$3; rm -rf $o; mkdir -p $o
for a in ${ARMS:-base.mixed stage.mixed base.twin stage.twin vanilla.twin}; do tree ${a%.*}; for i in $(seq 0 $((N - 1))); do
  ( timeout -k 5 ${TL:-400} $J $H/rand.jl $((i * S + 1)) $(((i + 1) * S)) ${a#*.} > $o/$a-$i 2> /dev/null || echo "EXIT $? $a-$i" >> $o/$a-$i ) & while [ $(jobs -r | wc -l) -ge ${JOBS:-16} ]; do wait -n; done; done; done; wait
