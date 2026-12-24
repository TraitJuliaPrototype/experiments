# decl-review, choice 4: reads of Julia's abstract containers, run at types of Julia's that break the contract
fw(A, body, r = "Int", w = "T") = "export W, g\nstruct W{T}; v::$A; end\nfunction g(w::W{T})::$r where {$w}\n$body\nend\n"
AVT = "AbstractVector{T}"
P(n, b, cl...; k...) = c(n, :pass, b, cl...; k...); R(n, b, cl...; k...) = c(n * "/wrong", :refuse, b, cl...; k...)
P("L:length-big", fw(AVT, "v = w.v\nreturn length(v)"), "g(W(Base.OneTo(big(3))))", "g(W(big(1):big(3)))", "g(W(0x01:0x03))", "g(W(Int128(1):Int128(3)))", "g(W(1:3))")
P("L:arith-big", fw(AVT, "v = w.v\nreturn length(v) + 1"), "g(W(Base.OneTo(big(3))))", "g(W(big(1):big(3)))")
P("L:size-big", fw(AVT, "v = w.v\nreturn size(v, 1)"), "g(W(Base.OneTo(big(3))))")
P("I:item", fw(AVT, "v = w.v\nreturn v[1]", "T"), "g(W(Base.OneTo(big(3))))", "g(W(1:3))", "g(W(reinterpret(Float32, Int32[1])))", "g(W(Base.IdentityUnitRange(1:3)))", "g(W(SubString.([\"a\"])))", "g(W(codeunits(\"ab\")))", "g(W(LinRange(1.0, 2.0, 3)))", "g(W(view([1, 2], 1:1)))", "g(W(BitVector([true])))", "g(W(PermutedDimsArray([1, 2], (1,))))", "g(W(skipmissing([1]).x))", "g(W(CartesianIndices((3,))))", "g(W(LinearIndices((3,))))", "g(W(Base.LogicalIndex([true])))")
P("I:iter", fw(AVT, "v = w.v\nfor x in v\nreturn x\nend\nreturn v[1]", "T"), "g(W(Base.OneTo(big(3))))", "g(W(CartesianIndices((3,))))", "g(W(Base.LogicalIndex([true])))", "g(W(eachindex([1])))", "g(W(StepRangeLen(1.0, 1.0, 3)))")
P("D:dict", "export D, g\nstruct D{K, V}; d::AbstractDict{K, V}; end\nfunction g(w::D{K, V})::V where {K, V}\nfor (k, v) in w.d\nreturn v\nend\nerror(\"empty\")\nend\n", "g(D(Dict(1 => 2)))", "g(D(IdDict(1 => 2)))", "g(D(Base.ImmutableDict(1 => 2)))", "g(D(ENV))", "g(D(pairs([1])))", "g(D(pairs((; a = 1))))", "g(D(WeakKeyDict(Ref(1) => 2)))")
P("D:get", "export D, g\nstruct D{K, V}; d::AbstractDict{K, V}; end\nfunction g(w::D{K, V}, k::K)::V where {K, V}\nreturn w.d[k]\nend\n", "g(D(Dict(1 => 2)), 1)", "g(D(ENV), \"PATH\")", "g(D(pairs([1])), 1)", "g(D(pairs((; a = 1, b = \"a\"))), :a)")
R("I:item-other", fw(AVT, "v = w.v\nreturn v[1]", "Int"), "g(W([\"a\"]))")
P("L:own-int", "export W, g, k\nstruct W{T}; v::AbstractVector{T}; end\nk(n::Int)::Int = n\nfunction g(w::W{T})::Int where {T}\nreturn k(length(w.v))\nend\n", "g(W(1:3))", "g(W(Int128(1):Int128(3)))", "g(W(UInt(1):UInt(3)))", "g(W(Base.OneTo(big(3))))")
P("I:own-item", "export W, g, k\nstruct W; v::AbstractVector{Int}; end\nk(n::Int)::Int = n\nfunction g(w::W)::Int\nreturn k(w.v[1])\nend\n", "g(W(1:3))", "g(W(Base.IdentityUnitRange(1:3)))", "g(W(view([1], 1:1)))")
