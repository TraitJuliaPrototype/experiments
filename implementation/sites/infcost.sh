#!/bin/bash
# the cost of Julia's inference, instructions a round (rounds 2 to 4 less round 1's process), in the compiler's own world as the runtime calls it: Base's functions at their own signatures; and 200 new small functions
# compiled in a session.   logs/infcost<-label>.log.   tools-local/onnode.sh -c 2 -m 16G -t 30:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); L=$H/logs/infcost${2:+-$2}.log; export TT=$(mktemp -d)
cat > $TT/inf.jl <<'J'
const C = Base.Compiler; const w = Base.get_world_counter()
const mis = [C.specialize_method(m, m.sig, Core.svec()) for f in (sort, print, show, collect, map, filter, join, split, copy, push!, get, parse, sum, reduce, string, replace) for m in methods(f) if m.sig isa DataType && !Base.has_free_typevars(m.sig)]
round_() = for mi in mis; Base.invoke_in_typeinf_world(C.typeinf_code, Base.invoke_in_typeinf_world(C.NativeInterpreter, w), mi, true); end
for _ in 1:parse(Int, ARGS[1]); round_(); end
J
cat > $TT/new.jl <<'J'
for i in 1:parse(Int, ARGS[1]); @eval $(Symbol(:f, i))(x) = (s = 0; for y in x; s += y * $i; end; string(s, " ", $i)); @eval $(Symbol(:f, i))([1, 2]); @eval $(Symbol(:f, i))(1.0:3.0); end
J
for t in "inf 1 4" "new 10 210"; do for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; read p x y <<< "$t"; [ "$p$a$f" = "inf${1%% *}" ] && header; v=(); for n in $x $y; do perf stat -r 3 -x, -e instructions:u -o $TT/p $J -t1 $f $TT/$p.jl $n > /dev/null 2>&1; v+=($(grep instr $TT/p | cut -d, -f1)); done
echo "$p	$a	${f:-product}	$(( (v[1] - v[0]) / (y - x) / 1000 )) k instructions a $([ $p = inf ] && echo round || echo function)" ); done; done; done > $L 2>&1; cat $L; rm -r $TT
