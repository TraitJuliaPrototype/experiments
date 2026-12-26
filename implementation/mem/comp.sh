#!/bin/bash
# comp.sh <MEM>...: comp's typed program (PROG: closed, the one that builds; or prog, refused also before: comp's finding 662) (../comp, five packages and `main`) as a trimmed binary with the trial; the session is unpatched
#   tools-local/onnode.sh -c 6 -m 40G -t 40:00 -- bash <here>/comp.sh base pre
M=$(cd "$(dirname "$0")" && pwd); source $M/env.sh; C=$M/../comp; TW=$TWP
export JT=$T LIB=$TW WORK=$W/comp${ARM:+-$ARM} DB=${MEM_DB:-$R/wt/mem-depot}/comp${ARM:+-$ARM} LOGS=$M/logs; mkdir -p $WORK; hd=$(head_of); source $C/common.sh; python3 $C/setup.py $WORK $LIB; arm typed; export MEM_TREE=$JT
echo "$hd"; L=$JT/usr/lib; N=${PROG:-closed}; PROG=$C/plain/$N.jl
$J --project=$PROJ -e 'using Lab' > $WORK/pre.log 2>&1
$J --project=$PROJ -e 'include(ARGS[1]); exit(main(String[]))' $PROG > $WORK/session-$N 2> $WORK/session-$N.err
one() { mode_of $1; export MEM_NAMES=1; w=$WORK/$N-$1; mkdir -p $w; s=$(date +%s.%N)
  $JT/julia -t 1 -J $L/julia/sys.so --startup-file=no --history-file=no --project=$PROJ --output-o $w/o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $(driver_of)/juliac-buildscript.jl $PROG --output-exe true > $w/build 2>&1; rc=$?
  e=$(date +%s.%N); f=$($JT/julia --startup-file=no $JT/usr/share/julia/julia-config.jl --ldflags --ldlibs)
  { echo "== $N MEM=$1 build exit $rc, errors $(grep -c '^Error #' $w/build), $(echo "$e - $s" | bc | cut -c1-5) s"; grep "^MEM|\|^TRIP\|^NONOTES\|saturated:" $w/build | cut -c1-300
    [ $rc = 0 ] && cc -o $w/exe -Wl,--whole-archive $w/o.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $(eval echo $f) -ljulia-internal && { $w/exe > $w/out 2> $w/err; echo "binary exit $?, output $(cmp -s $w/out $WORK/session-$N && echo equal || echo DIFFERS), size $(stat -c %s $w/exe)"; }
    grep "^MEMBER" $w/build | cut -c1-400; [ $rc = 0 ] || head -60 $w/build | cut -c1-300; rm -f $w/o.a; } > $w/res; }
for m in "$@"; do one $m & done; wait; for m in "$@"; do cat $WORK/$N-$m/res; done
