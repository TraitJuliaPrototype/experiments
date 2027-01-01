#!/bin/bash
# turns.sh <label> <rounds>: the object of the kept build, the four settings by turns on one node; then a trace of each, and the program by each against one file
#   base: the build's base; hooks: its script without the library's hooks; julia: this stage's Julia with the base's script; all: this stage's Julia, script, library
set -u; N=$1; RN=${2:-3}; B=${BUILD:-/p/tmp/$USER/tw/btime/tmp/jl_5wtWPn}; H=$(cd "$(dirname "$0")" && pwd); R=/p/projects/coen/julia-trait-bound
setting() { case $1 in
  base)  export JT=$R/wt/wrap-julia ROOT=$R/wt/tjoin-root DEP=depot; S= ;;
  hooks) export JT=$R/wt/wrap-julia ROOT=$R/wt/tjoin-root DEP=depot; S=/p/tmp/$USER/tw/btime/trim1/juliac-buildscript.jl ;;
  julia) export JT=$R/wt/btime-julia ROOT=$R/wt/btime-root DEP=depot-j; S=$R/wt/wrap-julia/test/trimming/juliac-buildscript.jl ;;
  all)   export JT=$R/wt/btime-julia ROOT=$R/wt/btime-root DEP=depot-j; S= ;; esac
  source $H/common.sh; [ -n "$S" ] && SCRIPT=$S; X=$U/t-$N-$1; }
V=${V:-base hooks julia all}
{ for v in $V; do ( setting $v; echo "== $v"; header; workdir $X; cp $B/driver.jl $X/
    [ -d $U/$DEP/compiled/v1.13/TraitDifferentialEquations ] || ( cd $X; $J --startup-file=no --project=. -e 'using Pkg; Pkg.precompile()' > pre.log 2>&1 ) ); done
for i in $(seq $RN); do for v in $V; do ( setting $v; t=$(now); obj $X $X/o.a --; echo "round $i  $v: exit $?, $(el $t) s, $(stat -c %s $X/o.a) bytes, load $(cut -d' ' -f1 /proc/loadavg)" ); done; done
for v in $V; do ( setting $v; t=$(now); obj $X $X/t.a -- --trace-compile=$X/t.trace --trace-compile-timing; echo "traced  $v: $(el $t) s, $(wc -l < $X/t.trace) instances, $(sed 's/^#= *//' $X/t.trace | awk '{s+=$1} END{print s}') ms"
  F="$($J --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs | tr -d "'")"; lib=$JT/usr/lib; cc -o $X/prog -Wl,--whole-archive $X/o.a -Wl,--no-whole-archive -lm -L$lib -L$lib/julia -Wl,-rpath,$lib -Wl,-rpath,$lib/julia $F -ljulia-internal; echo "  link: exit $?, $(stat -c %s $X/prog) bytes"
  for f in visit1 visit2 full wrong; do mkdir -p $X/r; (cd $X/r; rm -f *.png; cp $X/*.csv .; $X/prog $f.csv > $f.txt 2>&1; echo "  $f: exit $?, $(cat $f.txt *.png 2>/dev/null | md5sum)"); done ); done; } > $H/logs/turns-$N.log 2>&1; cat $H/logs/turns-$N.log
