# W-176: the raw invalidation log of loading StatsBase after the forks' work: the trees that reach the plain code
# of vcat(::Int64, ::Vector{Int64}), with the method whose insertion starts them.
using CSV, DataFrames, Statistics
df = CSV.read(ARGS[1], DataFrame); combine(df, names(df) .=> mean)
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
using StatsBase
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
# print each tree that contains vcat(Int64, Vector{Int64}): from the previous cause marker to the next
marks = [i for i in 1:length(log) if log[i] isa String]
start = 1
for m in marks
    seg = log[start:m]
    if any(x -> x isa Core.MethodInstance && x.specTypes == Tuple{typeof(vcat), Int64, Vector{Int64}}, seg)
        println("-- a tree ending in tag ", repr(log[m]), " (", length(seg), " entries):")
        for x in first(seg, 12); println("   ", x isa Core.MethodInstance ? x.specTypes : x isa Method ? string("METHOD ", x) : repr(x)); end
        m + 1 <= length(log) && println("   next: ", log[m+1] isa Method ? string("METHOD ", log[m+1]) : repr(log[m+1]))
    end
    global start = m + 1
end
