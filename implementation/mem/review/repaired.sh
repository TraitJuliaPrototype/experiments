# long.sh <tag> <programs>: each built with the repaired driver, no limit but the job's; linked and run
R=/p/projects/coen/julia-trait-bound; T=$R/wt/mem-julia; tag=$1; shift
export MEM_HERE=$R/wt/memrev-exp/implementation/mem JULIA_TREE=$T LIBRARY=$R/wt/mem-tw DEPOT=$R/wt/memrev-depot-mem MEM=built; source $MEM_HERE/env.sh; export TMPDIR=$R/wt/memrev-tmp
for f in "$@"; do ( n=$(basename $f .jl)-$tag; f=$(realpath $f); s=$(date +%s)
$J -J $T/usr/lib/julia/sys.so --project=$TWP --startup-file=no --history-file=no --output-o $TMPDIR/$n-o.a --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $R/wt/memrev-exp/implementation/mem/review/repaired-driver.jl $f --output-exe true > $TMPDIR/$n.log 2>&1; c=$?
L=$T/usr/lib; [ $c = 0 ] && cc -o $TMPDIR/$n -Wl,--whole-archive $TMPDIR/$n-o.a -Wl,--no-whole-archive -lm -L$L -L$L/julia -Wl,-rpath,$L -Wl,-rpath,$L/julia $($J --startup-file=no $T/usr/share/julia/julia-config.jl --ldflags --ldlibs) -ljulia-internal && r="$($TMPDIR/$n 2>&1 | head -c 200) | $($TMPDIR/$n a 2>&1 | head -c 200)"
echo "$n build $c in $(( $(date +%s) - s )) s: session $($J --startup-file=no --project=$TWP $f 2>&1 | head -c 100) | $($J --startup-file=no --project=$TWP $f a 2>&1 | head -c 100) ; binary $r" ) & done; wait
