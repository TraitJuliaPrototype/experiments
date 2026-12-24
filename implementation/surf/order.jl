# order.jl [first]: finding 759: does the verdict of fully typed code depend on what the session inferred before?
using TraitWorld
module M
center(v::Vector{Float64}) = map(x -> x - v[1], v)
centers(vs::Vector{Vector{Float64}}) = map(v -> sum(center(v)), vs)
total(vs::Vector{Vector{Float64}}) = sum(centers(vs))
end
"first" in ARGS && fully_typed(M.center, (Vector{Float64},))
"infer" in ARGS && Base.return_types(M.center, (Vector{Float64},))
"call" in ARGS && M.center([1.0, 2.0])
r = fully_typed(M.total, (Vector{Vector{Float64}},))
println(rpad(isempty(ARGS) ? "nothing before" : "center before: $(ARGS[1])", 26), isfullytyped(r), "  ", only(Base.return_types(M.centers, (Vector{Vector{Float64}},))))
isfullytyped(r) || println(first(split(sprint(show, MIME"text/plain"(), r), '\n'), 12) |> l -> join(l, "\n"))
