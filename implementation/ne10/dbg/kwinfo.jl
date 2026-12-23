using TraitWorld
const B = TraitWorld.Bounds
module M; using TraitWorld; ni(x) = x
struct D; c::Any; i::Any
 Base.@nospecializeinfer D(@nospecialize(c); @nospecialize(initialize = ni)) = new(c, initialize)
end
struct D2; c::Any; i::Any
 D2(c, an = c; initialize = ni) = new(c, initialize)
end
g(x; @nospecialize(k = 1)) = k
end
for f in (M.D, M.D2, M.g), km in methods(Core.kwcall, Tuple{NamedTuple, f isa Type ? Type{f} : typeof(f), Vararg{Any}})
    km.module === M || continue
    m = B.positional_method(km); println(km.sig, " -> ", m)
    m === nothing && continue
    ast = Base.uncompressed_ast(m); println("  ", ast.code)
    println("  body ", try B.body_method(m) catch e; e end)
    println("  ", try B._keywords(km) catch e; sprint(showerror, e) end)
end
