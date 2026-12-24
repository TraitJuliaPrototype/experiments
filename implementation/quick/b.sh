#!/bin/bash
# b.sh: way B: one image of Julia and the packages, written once (b/pk.so); the user's code as a package image on top of it
source $(dirname $0)/env.sh; D=$W/proj; B=$W/b; mkdir -p $B; export SAMPLE=$W/visit1.csv DECAY=$W/decay.jl; cd $W
{ hostname; cut -d' ' -f1-3 /proc/loadavg; date -Is
if [ ! -f $B/pk.so ]; then
cat > $B/pk.jl <<'P'
Base.reinit_stdio()
@eval Sys BINDIR = ccall(:jl_get_julia_bindir, Any, ())::String
@eval Sys STDLIB = $(abspath(Sys.BINDIR, "..", "share", "julia", "stdlib", string('v', VERSION.major, '.', VERSION.minor)))
Base.init_depot_path(); Base.init_load_path(); pushfirst!(LOAD_PATH, ENV["PROJ"])
import TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
# what is compiled into the image besides Julia's own: what a run of the program compiles without package images, but for
# the program's own functions (a list from --trace-compile; the packages' starts do not run while an image is written)
let M = Module(:Statements), n = 0, bad = 0
    for m in Base.loaded_modules_array(); Core.eval(M, :(const $(nameof(m)) = $m)); end
    for l in eachline(ENV["STATEMENTS"])
        occursin("Main.", l) && continue
        try; Core.eval(M, Meta.parse(first(split(l, " # ")))) === true ? (n += 1) : (bad += 1); catch; bad += 1; end
    end
    println("  statements taken ", n, ", not ", bad)
end
empty!(LOAD_PATH); empty!(DEPOT_PATH)
P
t=$(now); (cd $W/tmp && cp $W/visit1.csv . && $J --project=$D --pkgimages=no --compiled-modules=no --trace-compile=$W/tmp/st.jl -e 'include(ENV["DECAY"]); main(["visit1.csv"]); main(["none.csv"])' > /dev/null 2>&1); echo "the list: $(grep -c precompile $W/tmp/st.jl) statements, $(el $t) s"
t=$(now); STATEMENTS=$W/tmp/st.jl DECAY=$W/decay.jl PROJ=$D $J --project=$D -J $JR/usr/lib/julia/sys.so --output-o $B/pk.o --output-incremental=no $B/pk.jl; r=$?; echo "object exit $r $(el $t) s"; [ $r = 0 ] || exit 1
t=$(now); cc -shared -o $B/pk.so -Wl,--whole-archive $B/pk.o -Wl,--no-whole-archive -L$JR/usr/lib -L$JR/usr/lib/julia -Wl,-rpath,$JR/usr/lib -Wl,-rpath,$JR/usr/lib/julia -ljulia -ljulia-internal; r=$?; echo "link exit $r $(el $t) s"; [ $r = 0 ] || exit 1
fi
ls -la $JR/usr/lib/julia/sys.so $B/pk.so | awk '{print $5,$9}'
JB="$J -J $B/pk.so"
pc='using Pkg; t=time_ns(); Base.compilecache(Base.identify_package("Decay"), devnull, devnull); println("  image written in ", round((time_ns()-t)/1e9; digits=2), " s")'
pc2='t=time_ns(); Base.compilecache(Base.identify_package("Decay"), devnull, devnull); println("  image written in ", round((time_ns()-t)/1e9; digits=2), " s")'
for k in 1 2 3; do sed -i '$ a # edit '$RANDOM $D/Decay/src/Decay.jl; t=$(now); $JB --project=$D -e "$pc2"; echo "after an edit, whole command $(el $t) s"; done
for f in visit2 none visit2 visit2; do t=$(now); $JB --project=$D --trace-compile=$W/tmp/tcb.jl -e 'using Decay; exit(Decay.main(ARGS))' $f.csv; echo "run $f: exit $? $(el $t) s, compiled $(grep -c precompile $W/tmp/tcb.jl)"; done
t=$(now); $JB --project=$D -e 'using Decay'; echo "using Decay alone $(el $t) s"; t=$(now); $JB -e '0'; echo "julia with the packages alone $(el $t) s"
cat $W/tmp/tcb.jl | cut -c1-180; date -Is; } 2>&1 | tee $Q/logs/b.log
