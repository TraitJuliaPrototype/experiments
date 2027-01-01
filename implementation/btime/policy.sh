source /p/projects/coen/julia-trait-bound/wt/btime-exp/implementation/btime/common.sh; cd $U/using; header
go() { local n=$1; shift; rm -f pol.trace; $J --startup-file=no --project=. --trace-compile=pol.trace --trace-compile-timing "$@" > pol.log 2>&1; echo "== $n: exit $?, $(wc -l < pol.trace) instances, $(sed 's/^#= *//' pol.trace | awk '{s+=$1} END{print s}') ms"; sed 's/^#= *//' pol.trace | awk '$1>=15' | cut -c1-150; tail -3 pol.log; }
echo 'using TraitWorld; struct V0; a::Int; end; f0(x::V0) = x.a; f0(V0(1))' > pol.jl
go default pol.jl
go "facts no" --compile-by-facts=no pol.jl
go "facts no, t1, sys.so" -t 1 -J $JT/usr/lib/julia/sys.so --compile-by-facts=no pol.jl
go "facts no, experimental trim" -t 1 --compile-by-facts=no --experimental --trim=safe pol.jl
cat > out.jl <<'P'
Sys.__init__(); Base.reinit_stdio(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
include("pol.jl"); ccall(:_exit, Cvoid, (Cint,), 0)
P
go "output, no trim" -t 1 --compile-by-facts=no --output-o x.a --output-incremental=no out.jl
go "output, strip" -t 1 --compile-by-facts=no --output-o x.a --output-incremental=no --strip-ir --strip-metadata out.jl
go "output, trim" -t 1 --compile-by-facts=no --output-o x.a --output-incremental=no --experimental --trim=safe out.jl
go "output, trim, default policy" -t 1 --output-o x.a --output-incremental=no --experimental --trim=safe out.jl
