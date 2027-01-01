#!/bin/bash
# A deep run: one run of laws.sh per seed, side by side, then all of them together. Started again, it leaves out the seeds that are done.
#   deep.sh <dir> <first seed> <last seed> <runs side by side> <julia tree> [<TraitWorld tree> | plain] [options of laws.sh, as --time 240 --jobs 6]
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); D=$(realpath -m $1); A=$2; B=$3; P=$4; shift 4; mkdir -p $D
for s in $(seq $A $B); do
  [ -e $D/$s.rec ] && continue
  while [ $(jobs -rp | wc -l) -ge $P ]; do wait -n; done
  ( bash $H/laws.sh "$@" --seed $s --record $D/$s.part > $D/$s.log 2>&1; [ -e $D/$s.part ] && mv $D/$s.part $D/$s.rec ) &
  sleep 1
done; wait
source /p/projects/coen/julia-trait-bound/env.sh > /dev/null 2>&1; head -1 $D/$A.log; exec /p/projects/coen/julia-trait-bound/julia-vanilla/julia --startup-file=no $H/merge.jl $D
