#!/bin/bash
# The environments of the sweep, precompiled:   precompile.sh <base|fix> <demo|forks|nd>...
source "$(dirname "$0")/env.sh"; use $1; shift
for e in "$@"; do echo "== $e"; $J --startup-file=no --project=$(envdir $e) -e 'using Pkg; Pkg.precompile()' 2>&1 | tail -4; done
