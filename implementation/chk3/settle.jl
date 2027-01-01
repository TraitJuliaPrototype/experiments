# chk3: what a package's check named is settled by the consumer's, at the types it knows (finding: `sum-addsum`), whosever they are. W is checked alone at the bound.
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
UW = "using ..W\n"
SRT = w("(v::Vector{T})::Vector{T} where {T <: Comparable}", "sort(v)")   # (the bound states what a sort asks)
P1 = "export P1\nstruct P1; a::Int; end\n"
LT = "Base.isless(a::My, b::My)::Bool = a.raw < b.raw\n@implement Comparable My"
# an operation that the type has not, named at W's check: straight, through a second package, inside `map`; at W's own type, at Julia's
p("no-isless", SRT, S, u("f($V)"))
p("isless", SRT, S * LT, u("f($V)"); want = :ok)
m("own-struct-of-W", ["W"], u("f([P1(1), P1(2)])"), "W" => SRT * P1)
m("own-struct-of-W-right", ["W"], u("f([P1(1), P1(2)])"), "W" => SRT * P1 * "Base.isless(a::P1, b::P1)::Bool = a.a < b.a\n@implement Comparable P1"; want = :ok)
m("julias-nothing", ["W"], u("f([nothing, nothing])"), "W" => SRT)
m("julias-nothing-direct", ["W"], u("sort([nothing, nothing])"), "W" => SRT)
m("julias-int", ["W"], u("f([1, 2])"), "W" => SRT; want = :ok)
m("julias-string", ["W"], u("f([\"a\", \"b\"])"), "W" => SRT; want = :ok)
W2 = "using ..W\nexport g\nfunction g(v::Vector{T})::Vector{T} where {T <: Comparable}\nreturn f(v)\nend\n"
m("through", ["W,X,L", "L,W,X"], u("g($V)"), "W" => SRT, "X" => W2, "L" => S)
m("through-right", ["W,X,L", "L,W,X"], u("g($V)"), "W" => SRT, "X" => W2, "L" => S * LT; want = :ok)
p("mapped", SRT, S, u("map(f, [$V])"))
p("mapped-right", SRT, S * LT, u("map(f, [$V])"); want = :ok)
p("isless-some", SRT, S * "Base.isless(a::My, b::My)::Union{Bool, String} = a.raw == 1.0 ? \"a\" : true", u("f($V)"))
p("own-frame", w("(v::Vector{T})::Vector{T} where {T <: Comparable}", "(length(v) > 5 ? sort(v) : v)"), S, u("f($V)"))
# a branch that the type decides, and right ones
p("branch-union", w("(x::Union{T, Nothing})::Int where {T}", "(x === nothing ? 0 : 1)"), S, u("f(My(1.0))"); want = :ok)
SORTW = w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)")
p("sort-right", SORTW, NUM, u("f($V)"); want = :ok)
p("sum-right", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), NUM, u("f($V)"); want = :ok)
p("string-right", w("(x::T)::Int where {T}", "(x == x ? 1 : 0)"), S, u("f(My(1.0))"); want = :ok)
m("copy-right", ["W,L", "L,W"], u("f($V)"), "W" => w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), "L" => S; want = :ok)
m("reverse-right", ["W,L", "L,W"], u("f($V)"), "W" => w("(v::Vector{T})::T where {T}", "reverse(v)[1]"), "L" => S; want = :ok)
