# W-176: Base's small methods called from a run-time site at many closure types: one instance per type, or shared?
# julia [-J sysfacts.so with JULIA_COMPILE_BY_FACTS=1] --trace-compile=<log> pairs.jl
gs = Any[eval(:(y -> y * $i)) for i in 1:12]
ps = Any[Pair(:a, Pair(g, :b)) for g in gs]
function run(ps::Vector{Any})
    s = 0
    for p in ps
        a, b = p
        c = b.first
        s += length(string(a))
    end
    s
end
t = @elapsed run(ps)
println("T ", round(t * 1000, digits = 1), " ms")
