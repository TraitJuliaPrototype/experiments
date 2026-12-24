# fold3.jl: which construct keeps a `:foldable` function in a trait module from being evaluated by the compiler
using TraitWorld
module TM; using TraitWorld; @trait_module
F = Union{Missing,Int}
Base.@assume_effects :foldable f1(::Type{T}) where T = Base.nonmissingtype(T)
Base.@assume_effects :foldable f2(::Type{S}) where S = Base.nonmissingtype(fieldtype(S, 1))
Base.@assume_effects :foldable f3(::Type{S}) where S = (T = nothing; for n in fieldnames(S); T = Base.nonmissingtype(fieldtype(S, n)); end; T)
Base.@assume_effects :foldable f4(names::Tuple{Vararg{Symbol}}) = isempty(names) || :a in names
Base.@assume_effects :foldable f5(names::Tuple{Vararg{Symbol}}) = isempty(names)
Base.@assume_effects :foldable f6(names::Tuple{Vararg{Symbol}}, n::Symbol) = n in names
Base.@assume_effects :foldable f7(::Type{S}, names) where S = (c = false; for n in fieldnames(S); c |= n in names; end; c)
Base.@assume_effects :foldable f8(::Type{S}) where S = (c = false; for n in fieldnames(S); T = fieldtype(S, n); c |= T !== Int; end; c)
Base.@assume_effects :foldable f9(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, Base.nonmissingtype(fieldtype(S, n))); end; length(c))
end
struct A; a::Union{Missing,Int}; b::String; end
for (n, e) in ("nonmissingtype" => () -> Val(TM.f1(Union{Missing,Int})), "nonmissingtype(fieldtype)" => () -> Val(TM.f2(A)), "in a loop" => () -> Val(TM.f3(A)),
        "isempty || in" => () -> Val(TM.f4((:a,))), "isempty" => () -> Val(TM.f5((:a,))), "in" => () -> Val(TM.f6((:a,), :a)), "in, in a loop" => () -> Val(TM.f7(A, (:a,))),
        "|= !==" => () -> Val(TM.f8(A)), "push! nonmissingtype" => () -> Val(TM.f9(A)))
    println(rpad(n, 28), Base.return_types(e, Tuple{}))
end
Core.eval(TM, quote
Base.@assume_effects :foldable g1(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, fieldtype(S, n)); end; length(c))
Base.@assume_effects :foldable g2(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, 1); end; length(c))
Base.@assume_effects :foldable g3(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); push!(c, Base.nonmissingtype(fieldtype(S, n))); end; S)
Base.@assume_effects :foldable g4(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); T = Base.nonmissingtype(fieldtype(S, n)); push!(c, T); end; NamedTuple{fieldnames(S), Tuple{c...}})
Base.@assume_effects :foldable g5(::Type{S}) where S = (c = Any[]; for n in fieldnames(S); T = fieldtype(S, n); push!(c, T); end; NamedTuple{fieldnames(S), Tuple{c...}})
Base.@assume_effects :foldable g6(::Type{S}) where S = (c = Type[]; for n in fieldnames(S); push!(c, Base.nonmissingtype(fieldtype(S, n))); end; length(c))
Base.@assume_effects :foldable g7(::Type{S}) where S = Tuple{Any[Base.nonmissingtype(fieldtype(S, k)) for k in 1:fieldcount(S)]...}
Base.@assume_effects :foldable g8(::Type{S}) where S = Tuple{ntuple(k -> Base.nonmissingtype(fieldtype(S, k)), fieldcount(S))...}
end)
for f in (:g1, :g2, :g3, :g4, :g5, :g6, :g7, :g8, :f9)
    g = getfield(TM, f); e = @eval () -> Val($g(A))
    println(f, " ", Base.return_types(e, Tuple{}), " ", Base.infer_effects(g, Tuple{Type{A}}))
end
println(code_typed(TM.f9, Tuple{Type{A}}))
