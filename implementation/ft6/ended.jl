# What the library's late load ends of a plain session (as ../w134/plain.jl late), with the cause: the methods whose
# insertion ended plain code, from Julia's invalidation log (`jl_debug_method_invalidation`).
#     julia --project=../ft3/env_lib ended.jl <csv>
const csv = ARGS[1]
using Statistics
@eval using CSV, DataFrames
w = @eval () -> (df = CSV.read($csv, DataFrame); d = describe(df); c = names(df)[1]; s = sort(df, c);
                 g = combine(groupby(df, names(df)[end]), c => sum); nothing)
Base.invokelatest(w)
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
@eval using TraitWorld
ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
causes = Dict{String,Int}()
i = 1
pending = 0
for (k, x) in enumerate(log)
    if x isa Core.MethodInstance
        global pending += 1
    elseif x isa String && x == "jl_method_table_insert" && k > 1 && log[k-1] isa Method
        m = log[k-1]
        causes[string(m.name, " ", m.sig)] = get(causes, string(m.name, " ", m.sig), 0) + pending
        global pending = 0
    elseif x isa String && (x == "insert_backedges_callee" || x == "verify_methods" || startswith(x, "insert_backedges"))
        k + 1 <= length(log) || continue
        causes[string(x, ": ", log[k+1])] = get(causes, string(x, ": ", log[k+1]), 0) + 1
    end
end
println("log entries ", length(log))
for (c, n) in sort(collect(causes); by = last, rev = true)[1:min(end, 25)]
    println(lpad(n, 6), "  ", first(c, 200))
end
