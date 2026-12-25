#!/bin/bash
# 871.sh: which callers of an ended callee the backedges miss: the builder's case (cases.jl rounds) with the search for callers taken out
source "$(dirname "$0")/env.sh"; head_of; K=$R/wt/keep-exp/implementation/kept; rm -rf $R/wt/krv-work/keeps; mkdir -p $R/wt/krv-work/keeps; cp -r $K/pkgs/Keeps $R/wt/krv-work/keeps/
export JULIA_LOAD_PATH=@:$R/wt/krv-work/keeps:@stdlib
for b in "" callers; do echo "== BREAK=$b"; BREAK=$b jl $K/cases.jl rounds "" 2>&1 | cut -c1-600; done
