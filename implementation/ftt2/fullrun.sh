#!/bin/bash
# FT-T2: the full run before a merge, on the stage's trees: the corpus and the library's files, every gate, the ODE port's
# suite, the forks' session check, the four demonstrators trimmed.
#     tools-local/onnode.sh -c 16 -t 5:00:00 -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/check.sh $1 corpus lib
bash $H/gates.sh $1
bash $H/suites.sh $1 tde forks mbuilds
