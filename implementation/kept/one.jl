using TraitWorld; const TW = TraitWorld
ms = Method[]; Base.visit(m -> push!(ms, m), TW._BUILD_BASE)
for m in ms
    startswith(string(m.sig), "Tuple{typeof(sprint)") && (println(m.sig, " ", m.module); println(Base.uncompressed_ast(m)))
end
f(x) = sprint(showerror, x)
println(TW.fully_typed(f, (ArgumentError,)))
r = TW.fully_typed(f, (ArgumentError,)); foreach(println, r.nomethods_elsewhere); foreach(println, r.nomethods)
