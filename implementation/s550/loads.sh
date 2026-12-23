#!/bin/bash
# E-942 (b): the loads of prog/loads.jl, each in a process of its own, first the builds.
#     tools-local/onnode.sh -c 8 -m 30G -t 0:30:00 -- bash <this>
source "$(dirname "$0")/env.sh"; use with; L=$H/logs/loads${JULIA_TW_STRICT:+-strict}.log
{ echo "# loads.jl${JULIA_TW_STRICT:+ (strict)} | $(head_ with)"
  rm -rf $DEP/compiled/v1.13/NP*
  for a in "NPWhole" "NPWhole" "NPOwner NPUnion NPNumber NPMember" "NPOwner NPMember NPNumber NPUnion" "NPOwner NPUnion NPBoth" "NPOwner NPUnion NPBoth"; do
    echo "## $a"; timeout -k 5 600 $J --startup-file=no $H/prog/loads.jl $a 2>&1; done; } | cut -c1-900 > $L
