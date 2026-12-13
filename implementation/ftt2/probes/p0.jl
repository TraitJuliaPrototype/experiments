# FT-T2 probe P0 (before any change): T-199's refusal, a same-type method at a where variable bounded by a trait, and a
# fresh stand-in type declared under a set.
using TraitWorld
const TW = TraitWorld
function defmod(src)
    try
        Core.eval(Main, Meta.parse(src)); println("  defines")
    catch e
        println("  refused: ", first(sprint(showerror, e), 2500))
    end
end
for (name, body) in (("P0A", "export onemore\nfunction onemore(xs::X)::IntegerLike where {X <: HasLength}\n length(xs) + one(length(xs))\nend"),
                     ("P0B", "export addi\nfunction addi(a::T, b::T)::T where {T <: IntegerLike}\n a + b\nend"),
                     ("P0C", "export lesseq\nfunction lesseq(a::T, b::T)::Bool where {T <: IntegerLike}\n a <= b\nend"))
    println("== ", name, ": ", body)
    defmod("module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module\n$body\nend")
    M = Base.invokelatest(getglobal, Main, Symbol(name))
    for f in names(M; all = true)
        x = getglobal(M, f); x isa Function && parentmodule(x) === M && !startswith(string(f), "#") || continue
        for m in methods(x)
            cs = TW.check_signature(m); println("  sig: ", cs.sig)
            foreach(v -> println("    ", v.k, " ", v.name, " ", v.kind, " ", v.standin), cs.vars)
        end
    end
end
println("== a fresh type under IntegerLike")
S = try TW._unbound_type(:Opaque_9_under_IntegerLike, IntegerLike) catch e; e end
println(S)
if S isa Type
    TW._set_standin(S)
    @show S <: IntegerLike S <: Base.Equatable isconcretetype(S) TW.is_standin(S)
    @show Base.return_types(one, (S,)) Base.return_types(+, (S, S))
end
