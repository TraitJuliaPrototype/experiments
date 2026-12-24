using TraitWorld; const T=TraitWorld
loose(a::Vector{String}) = (l = readline(stdin); println(l); 0)
sg = Tuple{typeof(loose),Vector{String}}; init = Tuple{typeof(Base.reinit_stdio)}
println(typeof(stdin), " ", typeof(stdout))
println("--- alone"); show(stdout, MIME"text/plain"(), T.fully_typed_by_type(sg; beside=T._beside_main())); println()
println("--- init"); show(stdout, MIME"text/plain"(), T.fully_typed_by_type(init)); println()
println("--- beside"); show(stdout, MIME"text/plain"(), T.fully_typed_by_type(sg; beside=[T._beside_main(); init])); println()
