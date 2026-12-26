#!/bin/bash
# the library's image in this stage's depots
for e in on off; do (export ENGINE=$e; source "$(dirname "$0")/common.sh"; header; $J --project=$LIB -e 'using TraitWorld; @show isdefined(TraitWorld, :Bounds)') & done; wait
