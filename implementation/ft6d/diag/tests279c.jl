# Open issue 279, third probe: Base's methods at `(::Any)` or `(::Any, ::Any)` whose lowered code tests an argument with
# `isa` at an abstract type; each candidate then checked as a fully typed module's call at its variable
using TraitWorld
cands = Any[]
for nm in names(Base; all = true)
    isdefined(Base, nm) || continue
    f = getglobal(Base, nm)
    f isa Function || continue
    for m in methods(f)
        m.module === Base || continue
        u = Base.unwrap_unionall(m.sig)
        (u isa DataType && 2 <= length(u.parameters) <= 3 && all(p -> p === Any, u.parameters[2:end])) || continue
        src = try Base.uncompressed_ast(m) catch; continue end
        rs(a) = a isa Core.SSAValue ? src.code[a.id] : a
        for st in src.code
            Meta.isexpr(st, :call) && length(st.args) == 3 || continue
            g = rs(st.args[1]); x = rs(st.args[2]); t = rs(st.args[3])
            (g isa GlobalRef && g.name === :isa && x isa Core.SlotNumber && x.id in (2, 3) && t isa GlobalRef) || continue
            S = try getglobal(t.mod, t.name) catch; nothing end
            (S isa Type && !Base.isdispatchelem(S) && S !== Any) || continue
            push!(cands, (f, length(u.parameters) - 1, S)); break
        end
    end
end
println(length(cands), " candidates")
module M
using TraitWorld
@warn_not_fully_typed @trait_module
end
for (i, (f, n, S)) in enumerate(cands)
    nm = Symbol(:e, i)
    call = n == 1 ? :($f(x)) : :($f(x, x))
    Core.eval(M, :(export $nm; $nm(x::T) where {T} = ($call; nothing)))
end
r = check_fully_typed(M; own = true)
for c in r.methods
    i = parse(Int, string(c.method.name)[2:end])
    tests = filter(x -> occursin("type test", x), c.rests_on)
    isempty(tests) && continue
    println(cands[i][1], " (", cands[i][3], "): faults ", length(c.faults))
    foreach(x -> println("    ", first(x, 160)), tests[1:min(end, 3)])
end
