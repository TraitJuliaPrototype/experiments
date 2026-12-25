# cutoff.jl: what a check would not infer again if callers were ended only where a callee's answer changed (not built): of the instances inferred more
# than once, those that read no members themselves and whose changed callees all came out with the same answer and are not inlined
const FIRST = true
include(joinpath(@__DIR__, "session.jl"))
ms(x) = 1000 * Float64(reinterpret(Float16, x)); mi(c) = CC.get_ci_mi(c)
b = TW._build_base(); keep = CC.ClosedCheck(b; kept = true); CC.closed_errors!(keep.tables); keep.noted = Any[]; TW._CHECKS_KEPT[b] = keep
println("target: ", ask(M1)[2], " ms")
noted = Set{Any}(first.(keep.noted)); by = IdDict{Any,Vector{Any}}(); for c in keep.codes; push!(get!(() -> Any[], by, mi(c)), c); end
inlined(c) = (s = isdefined(c, :inferred) ? c.inferred : nothing; s !== nothing && CC.is_inlineable(s isa String ? Base._uncompressed_ir(c, s) : s))
answer(c) = (c.rettype, c.exctype, isdefined(c, :rettype_const) ? c.rettype_const : nothing, c.ipo_purity_bits)
same(c, d) = all(((x, y),) -> x === y || x isa Type && y isa Type && x == y, zip(answer(c), answer(d)))
stable(v) = all(i -> same(v[i-1], v[i]) && !inlined(v[i]) && !inlined(v[i-1]), 2:length(v))
n = [0, 0.0]; r = [0, 0.0]; s = [0, 0.0]
for (m, v) in by
    length(v) > 1 || continue; k = length(v) - 1; t_ = sum(ms(c.time_infer_self) for c in v[2:end])
    n .+= (k, t); m in noted && (r .+= (k, t); continue)
    all(e -> !(e isa Core.CodeInstance) || !haskey(by, mi(e)) || stable(by[mi(e)]), Iterators.flatten(c.edges for c in v)) && (s .+= (k, t))
end
println("inferred again: ", n, " (instances, ms); readers themselves ", r, "; would not be: ", s)
