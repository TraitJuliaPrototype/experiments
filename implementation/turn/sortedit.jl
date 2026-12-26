# a session that has checked a module which sorts at an open element: what each later definition of an `isless` costs, since the module's check rests on it
# (finding 1026). Times, then the questions the last edit asks, by kind.          sortedit.sh: STAGE=base|switch
using TraitWorld, Profile
const B = TraitWorld.Bounds
r1(x) = round(x; digits = 2)
t = @elapsed @eval module S; using TraitWorld; @enforce_fully_typed @trait_module; export g; (g(v::Vector{K})::Vector{K}) where {K} = sort(v); end
println("the module's end ", r1(t), " s")
edit(i) = (n = Symbol(:No, i); @eval(struct $n; x::Int; end); @elapsed @eval Base.isless(a::$n, b::$n)::Bool = a.x < b.x)
for i in 1:4; println("edit $i: ", r1(edit(i)), " s"); end
Profile.init(n = 10^8, delay = 0.002); Profile.clear(); @profile edit(5)
buf = IOBuffer(); Profile.print(IOContext(buf, :displaysize => (10^6, 300)); format = :flat, sortedby = :count, C = false, mincount = 15)
foreach(println, last(filter(l -> occursin("bounds.jl", l), split(String(take!(buf)), '\n')), 90))
const Q = Dict{Symbol,Tuple{Int,Base.IdDict{Any,Set{Any}}}}()
function count!(k, @nospecialize(a), @nospecialize(b)); c, d = get!(() -> (0, IdDict{Any,Set{Any}}()), Q, k); push!(get!(() -> Set{Any}(), d, a), objectid(b)); Q[k] = (c + 1, d); nothing; end
@eval B asked!(st::State, kind::Symbol, @nospecialize(a), @nospecialize(b) = nothing) = ($count!(kind, a, b); push!(reads_of(st), Ask(kind, a, b)); nothing)
edit(6); edit(7); empty!(Q); println("counted edit: ", r1(edit(8)), " s; asked, distinct")
for (k, (c, d)) in sort(collect(Q); by = x -> -x[2][1]); println("  ", rpad(k, 14), lpad(c, 9), lpad(sum(length, values(d); init = 0), 9)); end
