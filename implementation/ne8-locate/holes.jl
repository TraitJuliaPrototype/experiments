# Finding 384: every method whose index of its instances (`speckeyset`) names an empty place of its instances' list
# (`specializations`): the next growth of that index reads `nothing` as an instance (gf.c, `speccache_hash`).
#     julia --project=env holes.jl
function scan(lab)
    bad = Any[]; n = 0
    Base.visit(Core.methodtable) do m
        m isa Method || return
        s = m.specializations
        s isa Core.SimpleVector || return
        n += 1
        ks = m.speckeyset
        idx = Int[Int(k) for k in ks if k != 0]
        miss = [i for i in idx if i > length(s) || s[i] === nothing]
        holes = (f = findfirst(i -> s[i] === nothing, 1:length(s)); f === nothing ? 0 : count(i -> s[i] !== nothing, f:length(s)))
        isempty(miss) || push!(bad, (m.module, m.name, basename(string(m.file)), m.line, "list", length(s), "index", length(idx), "naming an empty place", length(miss), "after the first empty place", holes))
    end
    println(lab, ": ", n, " methods with a list, ", length(bad), " whose index names an empty place"); foreach(b -> println("   ", b), first(bad, 12))
end
scan("before TraitWorld")
using TraitWorld
Base.invokelatest(scan, "TraitWorld loaded")
using ODECore
Base.invokelatest(scan, "ODECore loaded")
# what any inference at a method's own signature does (`code_typed`, `return_types` at abstract types): an instance at a type
# with free variables (hash 0, kept at the list's back)
full = Any[]
for m in Base.MethodList(Core.methodtable).ms
    m.module === ODECore && m.specializations isa Core.SimpleVector || continue
    s = m.specializations
    all(x -> x !== nothing, s) && push!(full, m)
    vs = TypeVar[]; T = m.sig
    while T isa UnionAll; push!(vs, T.var); T = T.body; end
    isempty(vs) || Base.specialize_method(m, m.sig, Core.svec(vs...))
end
println("ODECore's methods whose list has no empty place, as loaded: ", length(full))
Base.invokelatest(scan, "an instance at each ODECore method's own signature made")
