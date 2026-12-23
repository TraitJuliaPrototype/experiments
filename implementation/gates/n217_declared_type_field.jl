# Gate (finding 513, review of m440; compiler §4.8): a field without a parameter that names the declared type is asked by the
# declaration: `struct A{T}; n::Union{Nothing,A{HT}}; f::Fi{T}; end` raises while `HT` is no member of `Q`, as `A{HT}` does.
# It fails on m440 1730ae0a5e, its merge with m368, and `next`.
#     julia --project=<TraitWorld> n217_declared_type_field.jl
# project: TraitWorld
using TraitWorld; @trait Q; struct HT; x::Int; end; struct MM; end; @implement Q MM; struct Fi{T<:Q}; x::T; end
fails = 0; row(n, ok) = (println(ok ? "PASS " : "FAIL ", n); ok || (global fails += 1); nothing)
decl(s) = try Core.eval(Main, Meta.parse(s)); :made catch e; while e isa LoadError; e = e.error; end; e isa TypeError ? :raises : rethrow() end
row("no member", decl("struct A1{T}; n::Union{Nothing,A1{HT}}; f::Fi{T}; end") === :raises)
row("no member, in a vector", decl("struct A2{T}; n::Vector{A2{HT}}; f::Union{Nothing,Fi{T}}; end") === :raises)
row("a member", decl("struct A3{T}; n::Union{Nothing,A3{MM}}; f::Fi{T}; end") === :made)
row("by parameter", decl("struct A4{T}; n::Union{Nothing,A4{T}}; f::Fi{T}; end") === :made)
row("not bound", decl("struct A5{T}; n::Union{Nothing,A5{HT}}; f::Vector{T}; end") === :made)
@implement Q HT
row("once a member", decl("struct A6{T}; n::Union{Nothing,A6{HT}}; f::Fi{T}; end") === :made)
fails == 0 || (println("n217_declared_type_field: FAILED"); exit(1))
println("n217_declared_type_field: OK")
