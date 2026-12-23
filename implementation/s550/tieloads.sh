#!/bin/bash
# E-947 (c): prog/tieloads.jl, each order in a process of its own.
#     tools-local/onnode.sh -c 8 -m 30G -t 0:30:00 -- bash <this>        (JULIA_TW_STRICT=1: strict)
source "$(dirname "$0")/env.sh"; use with; L=$H/logs/tieloads${JULIA_TW_STRICT:+-strict}.log
B="TBCore TBDiag TBTypes TBSparse"
{ echo "# tieloads.jl${JULIA_TW_STRICT:+ (strict)} | $(head_ with)"; rm -rf $DEP/compiled/v1.13/TB*
  for p in TBGlue1 TBGlue2 TBUser TBEarly; do echo "## the build of $p"; $J --startup-file=no -e "using $p" 2>&1 | grep -v "^ *@ \|^ *\[[0-9]*\] \|^└\|^in expression\|^$"; done
  while read -r a; do echo "## $a"; timeout -k 5 600 $J --startup-file=no $H/prog/tieloads.jl $a 2>&1 | grep -v "^ *@ \|^ *\[[0-9]*\] \|^└\|^in expression"; done <<X
$B @call
$B @call TBGlue1 @call
TBGlue1 @call
$B TBUser @call TBGlue1
TBGlue1 TBUser
TBGlue1 TBGlue2
TBGlue1 @call TBGlue2 @call
TBGlue2 TBGlue1
TBCore TBDiag TBTypes TBEarly
TBCore TBDiag TBTypes @call TBEarly @call TBSparse @call
TBCore TBDiag TBTypes TBEarly TBSparse TBUser
TBGlue1 TBEarly
TBEarlyT
X
} | cut -c1-700 > $L
