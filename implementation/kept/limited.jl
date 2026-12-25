# limited.jl: is a hidden recursion (`limiting.jl`) a real one? Each frame that would have limited a call of the target's own code, asked by itself from
# nothing: the instances it reaches there and not in the target's check, and the other way round; and the results that differ
include(joinpath(@__DIR__, "limiting.jl"))
reached(keep, mi) = Dict(CC.get_ci_mi(c) => (c.rettype, isdefined(c, :rettype_const) ? 1 : 0, c.exctype, c.ipo_purity_bits) for c in TW._reached_codes(keep, mi, Base.get_world_counter()))
function alone(mi)
    w, b = Base.get_world_counter(), TW._laid_base(); keep = TW._empty_program_check(b, w)
    TW._with_build_settings(() -> TW._in_compiler(Core.kwcall, w, (; keep), CC.closed_check, Any[mi], w)); keep
end
t = TW._LAST_ANSWER[]
for a in unique(LIMITING)
    x, y = reached(t, a), reached(alone(a), a)
    println("== ", a.specTypes, ": in the target ", length(x), " instances, alone ", length(y))
    for (n, p, q) in (("only in the target's", x, y), ("only alone", y, x)); for m in keys(p); haskey(q, m) || println("  ", n, ": ", first(string(m.specTypes), 200)); end; end
    for m in keys(x); haskey(y, m) && x[m] != y[m] && println("  differs: ", first(string(m.specTypes), 150), ": ", x[m], " | ", y[m]); end
end
