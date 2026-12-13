# FT-T1: a smoke probe of the stage's build: the library loads, Base's declarations, the iteration traits, the laws.
#     julia --project=<library> smoke.jl
t0 = time()
using TraitWorld
println("loaded in ", round(time() - t0, digits = 1), " s")
for f in (convert, Base.IteratorSize, Base.IteratorEltype, IndexStyle)
    println(f, ": ", [e[1] => e[2] for e in TraitWorld._entries(f)])
end
println("TraitBase declared: ", join(TraitBase.DECLARED, " "))
for (x, X) in ((Int[1], Reiterable{Int}), ("ab", Reiterable{Char, Int}), (Channel{Int}(1), Iterable{Int, Nothing}),
               (Channel{Int}(1), Reiterable), ([1], Indexable{Int}), (Int8(1), ConvertsTo{Float64}), (1, ConvertsTo{Float64}))
    println(typeof(x), " isa ", X, ": ", x isa X)
end
println("laws Reiterable: ", check_laws(Reiterable, Any[[1, 2], "ab", Dict(1 => 2)]))
println("laws ConvertsTo{Int}: ", check_laws(ConvertsTo{Int}, Any[Int8(2), 2.0, 2.5]))
println("Base.IteratorSize at a stand-in, declared: ",
        Core.Compiler.declared_function_result(Type{Base.IteratorSize}, Tuple{Type{Base.IteratorSize}, Type{Int}}))
