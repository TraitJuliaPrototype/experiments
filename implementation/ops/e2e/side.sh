#!/bin/bash
# ops: the five packages' table on the merged heads, side by side: ../../comp's packages at `unified`, these at `ops`. Since stage chk1 one entry of
# Numerics is refused in both (finding 700), and a strict module that is refused does not load: here Numerics and Lab warn instead (copies).
#     tools-local/onnode.sh -c 8 -m 43G -t 1:00:00 -- bash <this> <work dir> <unified: library, julia> <ops: library, julia>
H=$(cd "$(dirname "$0")" && pwd); W=$1; L=$H/../logs/e2e-merged; mkdir -p $W $L; ln -sfn $H/../../ne10 $W/ne10     # (where common.sh finds the setting that turns the engine on)
arm() { rm -rf $W/$1; cp -rL $2 $W/$1; rm -rf $W/$1/logs; sed -i 's/^@enforce_fully_typed @trait_module/@warn_not_fully_typed @trait_module/' $W/$1/typed/{Numerics,Lab}/src/*.jl; mkdir -p $W/w-$1 $W/d-$1 $L/$1; export LIB=$3 JT=$4 WORK=$W/w-$1 DB=$W/d-$1 LOGS=$L/$1; }
( arm unified $H/../../comp $2 $3; bash $W/unified/check.sh unified ) > $W/unified.out 2>&1 & ( arm ops $H $4 $5; bash $W/ops/check.sh ops; bash $W/ops/same.sh ) > $W/ops.out 2>&1 & wait
for a in unified ops; do echo "== $a"; cat $W/$a.out; done
