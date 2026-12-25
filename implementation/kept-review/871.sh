#!/bin/bash
# 871.sh: which callers of an ended callee the backedges miss: the builder's case (cases.jl rounds) with the search for callers taken out
source "$(dirname "$0")/env.sh"; head_of; K=$PH/../kept; rm -rf $KRV-work/keeps; mkdir -p $KRV-work/keeps; cp -r $K/pkgs/Keeps $KRV-work/keeps/
export JULIA_LOAD_PATH=@:$KRV-work/keeps:@stdlib
for b in "" callers; do echo "== BREAK=$b"; BREAK=$b jl $K/cases.jl rounds "" 2>&1 | cut -c1-600; done
