#!/bin/bash
# folds.sh: folds.jl under `all`.   tools-local/onnode.sh -c 2 -m 10G -t 0:10:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); export A=stage; source $D/../price/common.sh
{ header; $J --compile-by-facts=all $D/folds.jl; } > $D/logs/folds.log 2>&1
