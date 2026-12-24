#!/bin/bash
# rep: after.jl on the two libraries, engine off, after nothing, stdlibs, and CSV with DataFrames.   tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this> <label> [library…]
l=$1; shift; RH=$(cd "$(dirname "$0")" && pwd); W=$(cd $RH/../../.. && pwd)
for L in ${@:-chk2-tw rep-tw}; do ( export JT=$W/ops-julia2 LIB=$W/$L DB=$W/rep-depot-gates SETTING=off; source $RH/../ne8b/common.sh; header
  E=$W/rep-tmp/env-after-$L; rm -rf $E; cp -r $RH/../w134/env_lib $E; python3 - $E/Manifest.toml $LIB <<'P'
import re, sys
p, lib = sys.argv[1:]; s = open(p).read()
s = re.sub(r'(\[\[deps\.TraitWorld\]\](?:\n(?!\[\[)[^\n]*)*?\npath = ")[^"]*"', lambda m: m.group(1) + lib + '"', s); open(p, 'w').write(s)
P
  for ps in "" "LinearAlgebra SparseArrays Statistics Test Pkg REPL" "CSV DataFrames"; do $J --project=$E $RH/after.jl $ps > /dev/null 2>&1; for i in 1 2 3; do $J --project=$E $RH/after.jl $ps 2>&1 | grep -a "AFTER\|ERROR"; done; done ); done > $RH/logs/after-$l.log
cat $RH/logs/after-$l.log | cut -c1-900
