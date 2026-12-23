#!/bin/bash
# finding 623's proposed repair: precision, and what it does to 622's programs and to the 147 forms
H=$(cd "$(dirname "$0")" && pwd); export TREE=wt/t561-julia
$H/one.sh -L precfix.jl prec.jl > $H/logs/precfix.log
export L="-L precfix.jl" TAG=-precfix
for p in seg1 tag forms; do bash $H/rowsL.sh $p | tail -1; done
