#!/bin/bash
# m440-review (E-869): family.jl, each case in a process of its own, the family asked before the element joins or not.   TREE=<tree> family.sh
source "$(dirname "$0")/common.sh"; cd $H; $J -e 'using TraitWorld'
(header; for a in skip ask; do for c in subtype isa dispatch apply "apply in try" field; do $J family.jl "$c" $a 2>&1 | grep -E '^(node|subtype|isa|dispatch|apply|field) |signal'; done; done) > logs/family-$L.log
