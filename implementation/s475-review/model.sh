#!/bin/bash
# the set model over many seeds: model.sh <build> <signatures> <arguments> <first seed> <last seed> [novars] [nova]
#     tools-local/onnode.sh -c 16 -m 80G -t 0:40:00 -- bash <this> fix 400 2 1 16
source "$(dirname "$0")/env.sh"; b=$1 NS=$2 NA=$3 F=$4 LA=$5; shift 5; use $b; O="$*"; T=model-$b-$NA${O:+-${O// /-}}
$J --startup-file=no -e 'using TraitWorld' > /dev/null 2>&1; export J H NS NA O DEP T
seq $F $LA | xargs -P ${SLURM_CPUS_PER_TASK:-4} -I{} bash -c 'timeout -k 5 1500 $J --startup-file=no $H/prog/model.jl {} $NS $NA $O > $DEP/out/$T-{} 2>&1 || echo "EXIT $? seed {}" >> $DEP/out/$T-{}'
{ echo "# model.jl <seed> $NS $NA $O, seeds $F to $LA | $(head_ $b)"; for k in $(seq $F $LA); do cut -c1-900 $DEP/out/$T-$k; done; } > $H/logs/$T.log
{ echo "# sums:"; grep -h '^model seed' $H/logs/$T.log | sed 's/^[^:]*: //' | tr ';' '\n' | sed 's/^ *//' | awk '{n=$NF; $NF=""; s[$0]+=n} END{for(k in s) print "#   " k s[k]}' | sort; echo "# exits not 0: $(grep -c ^EXIT $H/logs/$T.log)"; } >> $H/logs/$T.log
