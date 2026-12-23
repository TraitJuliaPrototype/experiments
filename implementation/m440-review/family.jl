# m440-review (E-866): code compiled before a family bounded by a set is declared, then an element joins the bound.
#      family.jl <subtype|isa|dispatch|apply|field>
using TraitWorld; @trait Q; @trait R; struct HT end; struct E{T<:Q}; x::Int; end; struct N{T}; v::Union{Nothing,E{T}}; end
m(x::Q) = 1; m(x) = 2
const F = Dict("subtype" => () -> Vector{HT} <: Q, "isa" => (x = HT[]; () -> x isa Q), "dispatch" => (x = HT[]; () -> m(x)), "apply" => () -> E{Vector{HT}}, "apply in try" => () -> (try E{Vector{HT}} catch; 0 end), "field" => () -> N{Vector{HT}})
q(f) = try string(Base.invokelatest(f)) catch e; string(typeof(e)) end
f = F[ARGS[1]]
print(rpad(ARGS[1], 14), "before: ", q(f)); flush(stdout)
@implement Q Vector{T} where {T<:R}
print(", family: ", ARGS[2] == "ask" ? q(f) : "not asked"); flush(stdout)
@implement R HT
new = (F2 = eval(:(() -> $(Dict("subtype" => :(Vector{HT} <: Q), "isa" => :(HT[] isa Q), "dispatch" => :(m(HT[])), "apply" => :(E{Vector{HT}}), "apply in try" => :(E{Vector{HT}}), "field" => :(N{Vector{HT}}))[ARGS[1]]))); q(F2))
print(", member, new: ", new); flush(stdout); println(", member, old: ", q(f))
