#!/bin/bash
# part 1: what an interactive session pays for REPL before its first prompt: instructions and time of loading it, its image's size, and what the image holds.   logs/start<-label>.log
#   tools-local/onnode.sh -c 2 -m 16G -t 30:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/start${2:+-$2}.log; for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; echo "== $a ${f:-product}"; header; J="$J -t1 $f"; $J -e 'using REPL'
  for p in "0" "using REPL"; do perf stat -r 11 -x, -e instructions:u,task-clock -o $TMPDIR/st-$a $J -e "$p" > /dev/null; echo "$p	$(grep instr $TMPDIR/st-$a | awk -F, '{printf "%.1f M instructions (+- %s)", $1/1e6, $4}')	$(grep task $TMPDIR/st-$a | awk -F, '{printf "%.1f ms (+- %s)", $1, $4}')"; done
  $J -e 'using REPL; o = Base.pkgorigins[Base.PkgId(REPL)].cachepath; println("REPL image ", round(filesize(Base.ocachefile_from_cachefile(o)) / 1e6; digits = 2), " MB, ", o)'; $J $H/probes/inimage.jl REPL ); done; done > $L 2>&1; cat $L
