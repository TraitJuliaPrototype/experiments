#!/bin/bash
# plain-images.sh: the images of the standard libraries in wt/price-plain (v1.13.2 with PR 64004), written by pkgimage.mk's own command: the prompt
# takes REPL's bundled image without asking whether its source changed.   tools-local/onnode.sh -c 16 -t 30:00 -- bash <this>
A=plain+; source "$(dirname "$0")/common.sh"; U=$JT/usr/share/julia; rm -f $U/compiled/v1.13/REPL/*
JULIA_FALLBACK_REPL=true JULIA_CPU_TARGET=sysimage JULIA_NUM_PRECOMPILE_TASKS=16 JULIA_DEPOT_PATH=$U JULIA_LOAD_PATH=@stdlib:$JT/stdlib $JT/julia --startup-file=no -e \
  'Base.Precompilation.precompilepkgs(configs=[``=>Base.CacheFlags(debug_level=2, opt_level=3), ``=>Base.CacheFlags(check_bounds=1, debug_level=2, opt_level=3)]; strict=true)'
ls -la $U/compiled/v1.13/REPL
