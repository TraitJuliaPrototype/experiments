#!/bin/bash
# FT-L: n92b three times on the stage's build and three times on the heads (is its failure in r1 the stage's?)
H=$(cd "$(dirname "$0")" && pwd)
for i in 1 2 3; do bash $H/gates.sh n92b-ftl-$i 'n92b_*'; JT=julia-next bash $H/gates.sh n92b-heads-$i 'n92b_*'; done
