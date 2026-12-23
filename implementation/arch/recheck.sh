#!/bin/bash
# E-936, added later: rows whose error two packages make together, every module read again by the engine once all are defined.
#     tools-local/onnode.sh -c 8 -m 40G -t 40:00 -- bash wt/arch-exp/implementation/arch/recheck.sh C5 C6 O8
D=$(cd "$(dirname "$0")" && pwd); cd $D; export SETTING=on; source common.sh
{ header; for r in "$@"; do for v in bad good; do echo "=== $r-$v"; timeout 600 $J --project=$LIB rowrun.jl $r $v recheck 2>/dev/null | grep -P '^(R|OK|DONE)\t'; done; done; } > logs/rows-recheck.log
