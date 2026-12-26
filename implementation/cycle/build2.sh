#!/bin/bash
# finding 1039: trimmed builds from a session on a new depot, twice in the same depot, then a bundle, from a session under `all` and from a product session.
#   A=<arm> TWLIB=<library> tools-local/onnode.sh -c 12 -m 80G -t 1:30:00 -- bash <this> <label>        logs/builds-<label>.log
source "$(dirname "$0")/common.sh"; L=$1; X=$W/cycle-tmp/builds-$L; rm -rf $X; mkdir -p $X
for f in all no; do ( D=$X/depot-$f; mkdir -p $D $X/$f; export JULIA_DEPOT_PATH=$D:$R/.julia-depot: TMPDIR=$X/$f; cp $H/probes/crashprog.jl $TMPDIR/prog.jl; cd $TMPDIR
  $J --compile-by-facts=$f --project=$WORK -e 'include("prog.jl"); for (n, kw) in (("first", (;)), ("second", (;)), ("bundle", (; bundle = true))); t = @elapsed r = try; make_executable(main, "prog-$n"; kw...); "BUILT"; catch e; e isa TraitWorld.BuildError || rethrow(); string("FAILED ", e.what); end; println("SUM session ", ARGS[1], ", ", n, ": ", r, ", ", round(t; digits = 1), " s"); end' $f > $X/$f.log 2>&1
  for n in first second bundle; do p=prog-$n; [ -d $p ] && p=$(find $p -type f -perm -u+x -name "prog*" | head -1); [ -x "$p" ] && echo "      $n runs: $(./$p x 2>&1 | head -1)"; done >> $X/$f.log ) & done; wait
{ header; grep -h "SUM\|runs\|images\|signal\|ERROR" $X/all.log $X/no.log; } | tee $H/logs/builds-$L.log; rm -rf $X/depot-*
