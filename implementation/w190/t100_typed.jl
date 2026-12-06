module P
@noinline hh(x) = x
g4(v::Vector{Any}) = hh(v[1])
end
display(code_typed(P.g4, (Vector{Any},)))
