# Would rows of Base let the refused programs pass? The rows added in the session, then the option's answer.   one.sh rows.jl
using TraitWorld
const E = @__DIR__() * "/"
include(E * "rules.jl"); const R = Rules; const B = R.B
let T = TypeVar(:T), S = TypeVar(:S, T), V = TypeVar(:V, T), N = TypeVar(:N)
  d = Base._declare_base
  d(convert, (Type{Some{T}}, Some{S}), Some{T}, (T, S), @__LINE__)
  d(replace, (Vector{T}, Vararg{Pair{<:T,<:T}}), Vector{T}, (T,), @__LINE__)
  d(vcat, (Vector{T}, Vector{<:T}), Vector{T}, (T,), @__LINE__)
  d(Base.convert, (Type{NamedTuple{(:a,:b),Tuple{T,Int}}}, NamedTuple{(:a,:b),Tuple{S,Int}}), NamedTuple{(:a,:b),Tuple{T,Int}}, (T, S), @__LINE__)
end
Core.@latestworld
const LINES = readlines(E * "../noread/programs.txt")
for k in (39, 254, 272, 316, 336, 338, 462, 507)
  t = replace(unescape_string(LINES[k]), r"@trait Shape begin.*?\nend\n"s => "", "export Shape, area\n" => "")
  redirect_stderr(devnull) do; include_string(Main, "module Q$k\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport f\n$t\nend", "Q$k.jl"); end
  Base.invokelatest() do
    M = getfield(Main, Symbol("Q", k))
    for v in B.check_unions(B.named_methods(M)); v.method.name === :f && println(k, "  ", B.takes_unions(v) ? "takes a union" : "one: " * first(replace(B.one_type_line(v), r"\s+" => " "), 200)); end
  end
end
