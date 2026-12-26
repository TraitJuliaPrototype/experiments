# the time to walk each constant that the target's packages hold (`closed_note_constant!`, all of it, no depth limit): the largest ones
#   julia --project=<target's env> walk.jl
include(joinpath(@__DIR__, "..", "programs", "target.jl"))
const CC = Base.Compiler
found = Any[]
seen = Base.IdSet{Any}()
for m in unique!(Base.loaded_modules_array()), s in names(m; all = true)
    (Base.invokelatest(isdefinedglobal, m, s) && isconst(m, s)) || continue
    v = Base.invokelatest(getglobal, m, s)
    (v isa Module || v isa Type || v isa Function || isbits(v) || v in seen) && continue
    push!(seen, v)
    CC.closed_used_reset!(); CC.closed_note_constant!(v, Any); n = length(CC.closed_tables().walked)
    CC.closed_used_reset!(); t = @elapsed CC.closed_note_constant!(v, Any)
    push!(found, (n, t, string(m, ".", s), string(typeof(v))))
end
CC.closed_used_reset!()
sort!(found; by = first, rev = true)
println("constants ", length(found), ", all walked in ", round(1000 * sum(x -> x[2], found); digits = 1), " ms")
for x in first(found, 12); println(lpad(x[1], 9), " objects ", lpad(round(1000 * x[2]; digits = 2), 8), " ms  ", x[3], "::", first(x[4], 80)); end
