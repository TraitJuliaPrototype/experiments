# why a keyword method's keywords are not known (ODECore's)
using TraitWorld, ODECore
const B = TraitWorld.Bounds; const O = ODECore
for (km, _) in TraitWorld._package_methods(O)
    B.is_kwcall(km) || continue
    k = try B._keywords(km) catch e; "ERR " * first(sprint(showerror, e), 300) end
    k isa B.Keywords && continue
    println(km.sig, " ", km.line, "\n   -> ", k)
    m = B.positional_method(km); println("   pos ", m)
    m === nothing && continue
    c = Base.uncompressed_ast(m).code; for x in c[max(1,end-6):end]; println("     ", x); end
    println("   body ", try B.body_method(m) catch e; sprint(showerror, e) end)
end
