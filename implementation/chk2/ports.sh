#!/bin/bash
# chk2 (E-958): the three ports of ../arch2 at their first round's sources (first/), with its completed surface (../arch2/tier.jl): each reading's verdict.
#     tools-local/onnode.sh -c 6 -m 40G -t 30:00 -- bash wt/chk2-exp/implementation/chk1/ports.sh <label>
cd "$(dirname "$0")"
TAIL=1 bash one.sh ../arch2/check.jl containers-$1 ../chk1/first/containers ../../../arch2/tier.jl,trait.jl TraitCounters,TraitHeaps &
TAIL=1 bash one.sh ../arch2/check.jl toml-$1 ../chk1/first/toml ../../../arch2/tier.jl,trait.jl TraitTOML &
TAIL=1 bash one.sh ../arch2/check.jl stats-$1 ../chk1/first/stats ../../../arch2/tier.jl,trait.jl TraitStatistics &
wait; grep -h "^MODULE\|rror" logs/check-*-$1-$(basename ${LIB:-chk2-tw}).log | cut -c1-200
