#!/bin/bash
# decl, criterion 7: plain code without the library, at the base and at this stage: the methods of Base's and Core's functions, and what Julia
# infers of each exported function's methods at its own signature (../ft3/plain_results.jl); then what the library's load ends (../ops/ended.jl). logs/plain-*.log
#     tools-local/onnode.sh -c 8 -m 60G -t 2:00:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); W=$(cd $D/../../.. && pwd); T=$W/decl-tmp; mkdir -p $T; o=$D/logs/plain.log
{ for j in chk4-julia decl-julia; do export JT=$W/$j LIB=$W/$([ $j = chk4-julia ] && echo sc2-tw || echo decl-tw) SETTING=on; ( source $D/common.sh; header
    $J -e 'const seen = Base.IdSet{Any}(); L = String[]
      Base.visit(Core.methodtable) do m; m isa Method && push!(L, string(m.module, " ", m.sig)); end
      open(io -> foreach(l -> println(io, l), sort!(L)), ARGS[1], "w"); println(length(L), " methods")' $T/methods-$j.txt
    $J $D/../ft3/plain_results.jl $T/results-$j.txt | tail -1 ) & done; wait
  for x in methods results; do echo "$x: $(wc -l < $T/$x-chk4-julia.txt) lines before, $(wc -l < $T/$x-decl-julia.txt) after, $(diff $T/$x-chk4-julia.txt $T/$x-decl-julia.txt | grep -c '^[<>]') differ"; diff $T/$x-chk4-julia.txt $T/$x-decl-julia.txt | cut -c1-300 | head -40; done; } > $o 2>&1; cat $o
for j in chk4-julia decl-julia; do ( JT=wt/$j LIB=wt/$([ $j = chk4-julia ] && echo sc2-tw || echo decl-tw); cd $W/..; JT=$W/$j LIB=$W/$(basename $LIB) bash $D/../ops/ended.sh decl-$j TraitWorld ) & done; wait
mv $D/../ops/logs/ended-decl-*.log $D/logs/
