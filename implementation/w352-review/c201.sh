#!/bin/bash
# w352-review: C-201's cost on a script of blocks. blocks each with a failing use: `natural.jl` on `next` and on the fix rooted
# (logs/natural.log); here one block with 1, 20, 200 failing members, compile and run, and passing ones. Log logs/c201.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; L=$H/logs/c201.log; echo "# c201 $(date -Is) $(hostname)" > $L
for k in 1 2 3; do for c in next:julia-next:X=1 rooted:wt/w352r-julia:W352R_ROOT=1; do IFS=: read n t e <<< $c; l=$n; [ $n = rooted ] && l=r; DEP=$R/wt/w352r-depot/$l
  env $e JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: JULIA_LOAD_PATH=$DEP/pkgs:@stdlib $R/$t/julia -t1 --startup-file=no -e '
  using RP; using RP: run1, nspf, nspg
  blk(f, r) = Expr(:let, Expr(:block), Expr(:block, :(for i in 1:1; end), [:(run1($f, Val($k))) for k in r]...))
  t(f, r) = (e = blk(f, r); t0 = time_ns(); Core.eval(Main, e); round((time_ns() - t0) / 1e6; digits = 1))
  t(nspf, 1:1); t(nspg, 1:1)
  println("c201: ms per block, failing uses 1: ", t(nspf, 2:2), ", 20: ", t(nspf, 101:120), ", 200: ", t(nspf, 1001:1200), "; passing 1: ", t(nspg, 2:2), ", 20: ", t(nspg, 101:120), ", 200: ", t(nspg, 1001:1200))' 2>&1 | grep c201 | sed "s/^/$n: /" >> $L; done; done
