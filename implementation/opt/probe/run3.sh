#!/bin/bash
# so.jl on the library as it is and with library-fix.patch, then typed.jl with the patch (it needs it): logs/so-before.log, so-after.log, typed.log
#     tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; T=$R/wt/opt-tw
{ header; $J $D/so.jl; } > $L/so-before.log 2>&1
git -C $T apply $D/library-fix.patch
{ header; $J $D/so.jl; } > $L/so-after.log 2>&1
{ header; OPTIONS=OptionsTyped.jl $J $D/typed.jl; } > $L/typed.log 2>&1
git -C $T apply -R $D/library-fix.patch
