include(joinpath(@__DIR__, "parts_of.jl"))
# rule 3: a type of W's by its membership alone (W's own entries do not call the operation at it)
RB(st) = "export Ring\nstruct Ring{T}; items::Vector{T}; end\nBase.iterate(b::Ring{T}) where {T} = isempty(b.items) ? nothing : (b.items[1], 2)\nBase.iterate(b::Ring{T}, i::$st) where {T} = i > length(b.items) ? nothing : (b.items[i], i + 1)\nBase.length(b::Ring{T}) where {T} = length(b.items)\nBase.eltype(::Type{Ring{T}}) where {T} = T\n@implement Reiterable{T} Ring{T} where {T}\n@implement HasTLength{Int} Ring{T} where {T}\n" * MK
LOOP = "using ..W\nexport h\nfunction h(b::Ring{T})::Int where {T}\nn = 0\nfor x in b\nn += 1\nend\nreturn n\nend\n"
FIRST = "using ..W\nexport h\nfunction h(b::Ring{T})::Bool where {T}\nreturn iterate(b) === nothing\nend\n"
LEN = "using ..W\nexport h\nfunction h(b::Ring{T})::Int where {T}\nreturn length(b)\nend\n"
ANYR = "using ..W\nexport h\nfunction h(b::Ring{T})::Bool where {T}\nreturn any(x -> x === x, b)\nend\n"
COLL = "using ..W\nexport h\nfunction h(b::Ring{T})::Vector{T} where {T}\nr = T[]\nfor x in b\npush!(r, x)\nend\nreturn r\nend\n"
BOXU = "using ..W\nexport h\nfunction h(b::Iterable{T})::Int where {T}\nn = 0\nfor x in b\nn += 1\nend\nreturn n\nend\n"
R0 = "h(ring([1, 2]))"
for (n, x) in (("loop", LOOP), ("first", FIRST), ("length", LEN), ("any", ANYR), ("collect", COLL), ("box", BOXU))
    m("r3-$n-int-state", ["W,X"], u(R0), "W" => RB("Int"), "X" => x; want = :ok)
    m("r3-$n-any-state", ["W,X"], u(R0), "W" => RB("Any"), "X" => x; want = :ok)
end
WI = "Base.iterate(b::Ring{My})::String = \"a\""
for (n, x) in (("first", FIRST), ("box", BOXU))
    m("r3-$n-wrong", ["W,L,X", "W,X,L"], u("h(ring($V))"), "W" => RB("Int"), "L" => "using ..W\n" * S * WI, "X" => x)
end
m("r3-length-wrong", ["W,L,X", "W,X,L"], u("h(ring($V))"), "W" => RB("Int"), "L" => "using ..W\n" * S * "Base.length(b::Ring{My})::String = \"a\"", "X" => LEN)
m("r3-length-right", ["W,L,X", "W,X,L"], u("h(ring($V))"), "W" => RB("Int"), "L" => "using ..W\n" * S * "Base.length(b::Ring{My})::Int = 7", "X" => LEN; want = :ok)
# the trait's owner declares the membership of W's type
W3 = "export Ring\nstruct Ring{T}; items::Vector{T}; end\n" * MK
T3 = "using ..W\nexport Sz, sz\n@trait Sz begin\nsz(x::Sz)::Int\nend\nsz(b::Ring{T}) where {T} = length(b.items)\n@implement Sz Ring{T} where {T}\n"
m("r3-traits-owner", ["W,T,X"], u("h(ring([1, 2]))"), "W" => W3, "T" => T3, "X" => "using ..W, ..T\nexport h\nfunction h(b::Ring{T})::Int where {T}\nreturn sz(b)\nend\n"; want = :ok)
T4 = "export Sz, sz\n@trait Sz begin\nsz(x::Sz)::Int\nend\n"
W4 = "using ..T\n" * W3 * "T.sz(b::Ring{T}) where {T} = length(b.items)\n@implement Sz Ring{T} where {T}\n"
m("r3-types-owner", ["T,W,X"], u("h(ring([1, 2]))"), "W" => replace(W4, "T.sz(b" => "T.sz(b", "{T}" => "{E}", "Vector{E}" => "Vector{E}"), "T" => T4, "X" => "using ..W, ..T\nexport h\nfunction h(b::Ring{E})::Int where {E}\nreturn sz(b)\nend\n"; want = :ok)
m("r3-types-owner-wrong", ["T,W,X,L", "T,W,L,X"], u("h(ring($V))"), "W" => replace(W4, "{T}" => "{E}"), "T" => T4, "X" => "using ..W, ..T\nexport h\nfunction h(b::Ring{E})::Int where {E}\nreturn sz(b)\nend\n", "L" => "using ..W, ..T\n" * S * "T.sz(b::Ring{My})::String = \"a\"")
# rule 2: another method of the callee serves the call at run time
RD = "export rolling\nfunction rolling(f::Callable{Tuple{Vector{T}},T}, items::Vector{T}, n::Int)::Vector{T} where {T}\nw = T[]\nfor i in 1:n\npush!(w, f(items))\nend\nreturn w\nend\n"
RU = replace(RD, "::Vector{T} where" => " where")
CALLX(as) = "using ..W\nexport h\nfst(v::Vector{T}) where {T} = v[1]\nfunction h(v::Vector{T})::Vector{T} where {T}\nreturn $(as ? "@assume rolling(fst, v, 2)::Vector{T}" : "rolling(fst, v, 2)")\nend\n"
for (d, c, x) in (("decl", RD, CALLX(false)), ("undecl", RU, CALLX(true)))
    m("r2-$d-plain", ["W,X"], u("h([1, 2])"), "W" => c, "X" => x; want = :ok)
    m("r2-$d-later-function", ["W,X,L", "W,L,X"], u("h($V)"), "W" => c, "X" => x, "L" => "using ..W\n" * S * "function W.rolling(f::Function, items::Vector{My}, n::Int)::Vector{My}\nreturn My[f(\"a\")]\nend\n")
    m("r2-$d-later-callable", ["W,X,L", "W,L,X"], u("h($V)"), "W" => c, "X" => x, "L" => "using ..W\n" * S * "function W.rolling(f::Callable{Tuple{String},My}, items::Vector{My}, n::Int)::Vector{My}\nreturn My[f(\"a\")]\nend\n")
    m("r2-$d-later-right", ["W,X,L", "W,L,X"], u("h($V)"), "W" => c, "X" => x, "L" => "using ..W\n" * S * "function W.rolling(f::Callable{Tuple{Vector{My}},My}, items::Vector{My}, n::Int)::Vector{My}\nreturn My[f(items)]\nend\n"; want = :ok)
    m("r2-$d-later-plain", ["W,X,L", "W,L,X"], u("h($V)"), "W" => c, "X" => x, "L" => "using ..W\n" * S * "function W.rolling(f::Function, items::Vector{My}, n::Int)\nreturn My[f(\"a\")]\nend\n"; plain = ("L",))
end
# the callee does not keep to its statement: it hands the code to Julia's, which calls it at another type; or keeps it in a box
m("r2-callee-base", ["W,X"], u("h([1, 2])"), "W" => "export app\nfunction app(f::Callable{Tuple{Vector{T}},T}, items::Vector{T})::Vector{T} where {T}\nreturn map(f, items)\nend\n", "X" => "using ..W\nexport h\nfst(v::Vector{T}) where {T} = v[1]\nfunction h(v::Vector{T})::Vector{T} where {T}\nreturn app(fst, v)\nend\n")
m("r2-callee-sum", ["W,X"], u("h([1, 2])"), "W" => "export app\nfunction app(f::Callable{Tuple{Vector{T}},Int}, items::Vector{T})::Int where {T}\nreturn count(x -> f(x) > 1, items)\nend\n", "X" => "using ..W\nexport h\nfst(v::Vector{T}) where {T} = 1\nfunction h(v::Vector{T})::Int where {T}\nreturn app(fst, v)\nend\n")
m("r2-callee-any", ["W,X"], u("h([1, 2])"), "W" => "export app\nfunction app(f::Callable{Tuple{Vector{T}},Int}, items::Vector{T})::Int where {T}\ng::Function = f\nreturn g(1)::Int\nend\n", "X" => "using ..W\nexport h\nfst(v::Vector{T}) where {T} = 1\nfunction h(v::Vector{T})::Int where {T}\nreturn app(fst, v)\nend\n")
# 704's kin at declared places: the contract itself, by a membership of Julia's
m("contract-iterate", ["W,X,L", "L,W,X"], u("h($V)"), "W" => "export f\nfunction f(v::Iterable{T})::Int where {T}\nn = 0\nfor x in v\nn += 1\nend\nreturn n\nend\n", "X" => "using ..W\nexport h\nfunction h(v::Vector{T})::Int where {T}\nreturn f(v)\nend\n", "L" => S * "Base.iterate(v::Vector{My})::Union{Nothing, String, Tuple{My, Int}} = length(v) == 2 ? \"no pair\" : nothing")
m("contract-length", ["W,L", "L,W"], u("f($V)"), "W" => "export f\nfunction f(v::HasTLength{Int})::Int\nreturn length(v)\nend\n", "L" => S * "Base.length(v::Vector{My})::String = \"a\"")
# what a build leaves: L's method gives a value of no known type
ANY = w("(v::Vector{T})::Bool where {T}", "any(x -> x === x, v)")
m("ahead-ref", ["W,L", "L,W"], u("f($V)"), "W" => ANY, "L" => S * "const K = Ref{Any}(nothing)\nBase.iterate(v::Vector{My}) = K[]"; want = :ok)
m("ahead-ref-state", ["W,L", "L,W"], u("f($V)"), "W" => ANY, "L" => S * "const K = Ref{Any}(2)\nBase.iterate(v::Vector{My}) = (v[1], K[])\nBase.iterate(v::Vector{My}, i::Any) = nothing"; want = :ok)
m("ahead-sum", ["W,L", "L,W"], u("f($V)"), "W" => w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), "L" => NUM * "const K = Ref{Any}(nothing)\nBase.mapreduce_first(f::typeof(identity), op::typeof(Base.add_sum), x::My) = K[]"; want = :ok)
