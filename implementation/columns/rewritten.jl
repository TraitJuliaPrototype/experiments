# The refused programs as their authors can write them, asked again with `T` open.   one.sh rewritten.jl

using TraitWorld
const B = TraitWorld.Bounds
for (k, t) in enumerate(("function f(v::Vector{T})::Some{T} where {T}; return Some{T}(v[1]); end", "function f(v::Vector{T})::NamedTuple{(:a, :b),Tuple{T,Int}} where {T}; return NamedTuple{(:a, :b),Tuple{T,Int}}((v[1], length(v))); end",
    "function f(v::Vector{T}, w::Vector{T})::Dict{T,Int} where {T}\n d = Dict{T,Int}()\n for (i, y) in enumerate(v)\n d[y] = i\n end\n return d\nend",
    "function f(v::Vector{T}, x::T, y::T)::Vector{T} where {T}\n return T[isequal(z, x) ? y : z for z in v]\nend"))
  redirect_stderr(devnull) do; include_string(Main, "module Z$k\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport f\n$t\nend", "Z$k.jl"); end
  Base.invokelatest(() -> for v in B.check_unions(B.named_methods(getfield(Main, Symbol("Z", k)))); println(replace(t, "\n" => "; "), "  =>  ", B.takes_unions(v) ? "takes a union" : "one: " * first(replace(B.one_type_line(v), r"\s+" => " "), 160)); end)
end
