#!/bin/bash
# Link and run the asserted branch (`Core._declared_wider`) of prog/wide.jl and prog/wide2.jl on julia fts2.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -- bash <this> <tag>
R=/p/projects/coen/julia-trait-bound; ulimit -c 0; source $R/env.sh > /dev/null 2>&1
H=$R/wt/fts2-review-exp/implementation/fts2-review; T=$R/wt/fts2-julia; J=$T/julia
LIB=$($J --startup-file=no -e 'print(joinpath(Sys.BINDIR, "..", "lib"))')
CFG="$J --startup-file=no -e include(joinpath(Sys.BINDIR,Base.DATAROOTDIR,\"julia\",\"julia-config.jl\")) --"
L=$H/logs/wide-$1.log; O=$(mktemp -d)
echo "# wide $1 $(date -Is) $(hostname) | julia $(git -C $T log -1 --format=%h)" > $L
for p in wide wide2; do
  nice -n 10 $J -t 1 -J $LIB/julia/sys.so --startup-file=no --history-file=no --output-o $O/$p-o.a --output-incremental=no \
    --strip-ir --strip-metadata --experimental --trim=safe $T/test/trimming/juliac-buildscript.jl $H/prog/$p.jl --output-exe true > $O/$p.build 2>&1
  echo "== $p: object exit $?" >> $L; grep -E 'Trim verify|asserted|Error #|write\(' $O/$p.build | cut -c1-300 >> $L
  cc -o $O/$p -Wl,--whole-archive $O/$p-o.a -Wl,--no-whole-archive -lm -L$LIB -L$LIB/julia -Wl,-rpath,$LIB -Wl,-rpath,$LIB/julia $($CFG --ldflags --ldlibs) -ljulia-internal >> $L 2>&1
  echo "   link exit $?" >> $L
  $O/$p x > $O/$p.out 2>&1; echo "   binary with an argument (the asserted branch): exit $?" >> $L; head -c 600 $O/$p.out >> $L; echo >> $L
  $J --startup-file=no -e "include(\"$H/prog/$p.jl\"); println(\"   session: main returns \", main([\"x\"]))" >> $L 2>&1
done
rm -rf $O; cat $L
