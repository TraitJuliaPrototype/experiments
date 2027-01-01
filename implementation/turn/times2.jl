# a module that sorts at an open element (row CB86), N times in one session after another that did: time, processor time, collection, compiling, memory
using TraitWorld
Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
src = Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows/cb86_refuse.jl")).package
@eval module S; using TraitWorld; @enforce_fully_typed @trait_module; export g; (g(v::Vector{K})::Vector{K}) where {K <: Comparable} = sort(v); end
cpu() = (ts = zeros(Int, 2); ccall(:clock_gettime, Cint, (Cint, Ptr{Int}), 3, ts); ts[1] + ts[2] / 1e9)
for k in 1:parse(Int, get(ENV, "N", "6"))
    c = cpu(); r = @timed include_string(Main, replace(src, "N_CB86" => "N_CB86_$k")); c = cpu() - c
    println("module ", k, ": ", round(r.time; digits = 2), " s, cpu ", round(c; digits = 2), ", gc ", round(r.gctime; digits = 2), ", compile ", round(r.compile_time; digits = 2),
            " (again ", round(r.recompile_time; digits = 2), "), ", r.bytes >> 20, " MB, heap ", Base.gc_live_bytes() >> 20, " MB"); flush(stdout)
end
