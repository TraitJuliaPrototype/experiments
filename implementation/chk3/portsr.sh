#!/bin/bash
# chk3 (E-958): the statistics port's first round with its genuine faults repaired and nothing else (first-r/).   portsr.sh <label>
cd "$(dirname "$0")"
TAIL=1 bash one.sh ../arch2/check.jl statsr-$1 ../chk1/first-r/stats ../../../arch2/tier.jl,trait.jl TraitStatistics
grep -h "^MODULE\|rror" logs/check-statsr-$1-$(basename ${LIB:-chk3-tw}).log | cut -c1-200
