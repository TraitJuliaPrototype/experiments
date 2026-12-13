# GT-42: the methods at the library's sets (the walk's targets at its image's activation), by the owner of the
# method's function and of the method. Which of them can code compiled before the image call?
using TraitWorld
const TW = TraitWorld
inimage(x) = ccall(:jl_object_in_image, UInt8, (Any,), x) != 0
mods_of(m::Module) = (r = Module[m]; for n in names(m; all = true); isdefined(m, n) || continue; v = getfield(m, n); v isa Module && v !== m && parentmodule(v) === m && append!(r, mods_of(v)); end; r)
const TWMODS = Set(mods_of(TW))
ownmod(m::Module) = m in TWMODS
sets = Set{Core.TypeName}()
for M in TWMODS, n in names(M; all = true)
    isdefined(M, n) || continue
    v = getfield(M, n)
    v isa Type || continue
    u = Base.unwrap_unionall(v)
    u isa DataType && isabstracttype(u) && ownmod(u.name.module) && push!(sets, u.name)
end
mentions(t, tns) = t isa DataType ? (t.name in tns || any(p -> mentions(p, tns), t.parameters)) :
                   t isa UnionAll ? (mentions(t.var.ub, tns) || mentions(t.var.lb, tns) || mentions(t.body, tns)) :
                   t isa Union ? (mentions(t.a, tns) || mentions(t.b, tns)) : t isa Core.TypeofVararg ? (isdefined(t, :T) && mentions(t.T, tns)) : false
counts = Dict{Tuple{Bool, Bool}, Int}()
examples = Dict{Tuple{Bool, Bool}, Vector{String}}()
Base.visit(Core.methodtable) do m
    mentions(m.sig, sets) || return
    ft = Base.unwrap_unionall(m.sig).parameters[1]
    fu = Base.unwrap_unionall(ft)
    fmod = fu isa DataType ? (fu.name === Type.body.name ? (let a = Base.unwrap_unionall(fu.parameters[1]); a isa DataType ? a.name.module : Core end) : fu.name.module) : Core
    k = (ownmod(fmod), ownmod(m.module))
    counts[k] = get(counts, k, 0) + 1
    ex = get!(examples, k, String[])
    length(ex) < 12 && push!(ex, sprint(show, m))
end
println("sets of the library: ", length(sets))
for (k, c) in sort(collect(counts))
    println("function the library's = $(k[1]), method the library's = $(k[2]): $c")
    foreach(e -> println("    ", e), examples[k])
end
