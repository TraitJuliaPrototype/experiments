# chk3: modules that meet at a member of a family: who holds the later method to the contract (711), and whose method is it (712).
# W owns the family (or Julia does), L the type `My`, X a generic user, T a trait's owner. `S`, `NUM`, `RING`, `MK`: ../chk2-review/parts_of.jl.
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
WLX = ["W,L,X", "W,X,L"]; UW = "using ..W\n"
RG = replace(RING, "export Ring, f" => "export Ring") * "@implement HasTLength{Int} Ring{T} where {T}\n" * MK
fn(sig, body) = "export h\nfunction h$sig\n$body\nend\n"
LOOPX = UW * fn("(b::Ring{T})::Int where {T}", "n = 0\nfor x in b\nn += 1\nend\nreturn n")
ELEMX = UW * fn("(b::Ring{T})::Vector{T} where {T}", "r = T[]\nfor x in b\npush!(r, x)\nend\nreturn r")
ANYX = UW * fn("(b::Ring{T})::Bool where {T}", "return any(x -> x === x, b)")
LENX = UW * fn("(b::Ring{T})::Int where {T}", "return length(b)")
BOXX = UW * fn("(b::Reiterable{T})::Int where {T}", "n = 0\nfor x in b\nn += 1\nend\nreturn n")
R1 = "h(ring($V))"
# the family's own owner is wrong
m("own-iterate", ["W,X"], u("h(ring([1, 2]))"), "W" => replace(RG, "Base.iterate(b::Ring{T}) where {T} = iterate(b, 1)" => "function Base.iterate(b::Ring{T})::Union{Nothing, String} where {T}\nreturn \"a\"\nend"), "X" => LOOPX)
m("own-length", ["W,X"], u("h(ring([1, 2]))"), "W" => replace(RG, "Base.length(b::Ring{T}) where {T} = length(b.items)" => "function Base.length(b::Ring{T})::String where {T}\nreturn \"a\"\nend"), "X" => LENX)
m("own-elem", ["W,X"], u("h(ring([1, 2]))"), "W" => replace(RG, "(b.items[i], i + 1)" => "(\"a\", i + 1)"), "X" => ELEMX)
m("own-none", ["W,X"], u("h(ring([1, 2]))"), "W" => replace(RG, "Base.length(b::Ring{T}) where {T} = length(b.items)\n" => ""), "X" => UW * fn("(b::HasTLength{Int})::Int", "return length(b)"))
m("own-box", ["W,X"], u("h(ring([1, 2]))"), "W" => replace(RG, "Base.length(b::Ring{T}) where {T} = length(b.items)" => "function Base.length(b::Ring{T})::String where {T}\nreturn \"a\"\nend"), "X" => UW * fn("(b::HasTLength{Int})::Int", "return length(b)"))
# L at one member: every place of the contract
for (n, x) in (("loop", LOOPX), ("collect", ELEMX), ("any", ANYX), ("box", BOXX))
    m("it-result/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::String = \"a\"", "X" => x)
    m("it-some/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, String, Tuple{My, Int}} = length(b.items) == 2 ? \"a\" : nothing", "X" => x)
    m("it-elem/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{String, Int}} = (\"a\", 3)", "X" => x)
    m("it-state/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My}, i::Int)::String = \"a\"", "X" => x)
    m("it-newstate-half/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], \"a\")", "X" => x)
    m("it-newstate/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], \"a\")\nBase.iterate(b::Ring{My}, s::String)::Union{Nothing, Tuple{My, String}} = nothing", "X" => x)   # (the callers know the state of `Ring{T}`)
    m("it-right/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, Int}} = (b.items[1], 2)", "X" => x; want = :ok)
    m("it-right-both/$n", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, Int}} = (b.items[1], 2)\nBase.iterate(b::Ring{My}, i::Int)::Union{Nothing, Tuple{My, Int}} = nothing", "X" => x; want = :ok)
end
# X uses the state's type, which the contract does not state: right with W's method, and L's own state is right by the contract
STATEX = UW * fn("(b::Ring{T})::Int where {T}", "r = iterate(b)\nreturn r === nothing ? 0 : r[2] + 1")
m("state-used/newstate", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, String}} = (b.items[1], \"a\")\nBase.iterate(b::Ring{My}, s::String)::Union{Nothing, Tuple{My, String}} = nothing", "X" => STATEX)
m("state-used/right", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, Int}} = (b.items[1], 2)", "X" => STATEX; want = :ok)
p("state-used/vector", w("(v::Vector{T})::Int where {T}", "(r = iterate(v); r === nothing ? 0 : r[2] + 1)"), S * "Base.iterate(b::Vector{My})::Union{Nothing, Tuple{My, String}} = (b[1], \"a\")\nBase.iterate(b::Vector{My}, s::String)::Union{Nothing, Tuple{My, String}} = nothing", u("f($V)"))
# operations at the type, and what stands beside the contract
COLX = UW * fn("(b::Ring{T})::Vector{T} where {T}", "return T[x for x in b]")
m("eltype", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.eltype(::Type{Ring{My}}) = String", "X" => COLX)
m("eltype-right", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.eltype(::Type{Ring{My}}) = My", "X" => COLX; want = :ok)
m("size", WLX, u(R1), "W" => RG, "L" => UW * S * "Base.IteratorSize(::Type{Ring{My}}) = Base.IsInfinite()", "X" => COLX)
# a method that serves a part and shadows the family's
IDX = w("(v::Vector{T})::T where {T}", "v[1]")
p("index-ambiguous", IDX, S * "Base.getindex(v::Vector{My}, i::Integer)::My = My(1.0)", u("f($V)"))
p("index-wrong", IDX, S * "Base.getindex(v::Vector{My}, i::Int)::String = \"a\"", u("f($V)"))
p("index-right", IDX, S * "Base.getindex(v::Vector{My}, i::Int)::My = My(1.0)", u("f($V)"); want = :ok)
p("index-aside", IDX, S * "Base.getindex(v::Vector{My}, i::String)::String = i", u("f($V)"); want = :ok)
p("set-wrong", w("(v::Vector{T})::T where {T}", "(v[1] = v[2]; v[1])"), S * "Base.setindex!(v::Vector{My}, x::My, i::Int)::Int = 1 + length(1:\"a\")", u("f($V)"))
p("push-wrong", w("(v::Vector{T})::Int where {T}", "length(push!(v, v[1]))"), S * "Base.push!(v::Vector{My}, x::My)::String = \"a\"", u("f($V)"))
p("push-right", w("(v::Vector{T})::Int where {T}", "length(push!(v, v[1]))"), S * "Base.push!(v::Vector{My}, x::My)::Vector{My} = v", u("f($V)"); want = :ok)
LENV = w("(v::Vector{T})::Int where {T}", "length(v)")
p("length-wrong", LENV, S * "Base.length(v::Vector{My})::String = \"a\"", u("f($V)"))
p("length-right", LENV, S * "Base.length(v::Vector{My})::Int = 2", u("f($V)"); want = :ok)
p("length-int8", LENV, S * "Base.length(v::Vector{My})::Int8 = Int8(2)", u("f($V)"))
p("size-wrong", w("(v::Vector{T})::Int where {T}", "size(v)[1]"), S * "Base.size(v::Vector{My})::Tuple{String} = (\"a\",)", u("f($V)"))
# L's own family inside the member, an abstract type of L's, a union
P2 = "export Pq\nstruct Pq{T}; a::T; end\n"
VP = "[Pq(1), Pq(2)]"
for (n, wf) in (("count", w("(v::Vector{T})::Int where {T}", "count(x -> x === x, v)")), ("loop", w("(v::Vector{T})::T where {T}", "(n = v[1]; for x in v; n = x; end; n)")))
    p("inner-wrong/$n", wf, P2 * "function Base.iterate(v::Vector{Pq{T}})::Union{Nothing, Tuple{String, Int}} where {T}\nreturn (\"a\", 2)\nend", u("f($VP)"))
    p("inner-right/$n", wf, P2 * "function Base.iterate(v::Vector{Pq{T}})::Union{Nothing, Tuple{Pq{T}, Int}} where {T}\nreturn (v[1], 2)\nend", u("f($VP)"); want = :ok)
end
p("under-wrong", LENV, "export My\nabstract type Ab end\nstruct My <: Ab; raw::Float64; end\nBase.length(v::Vector{<:Ab})::String = \"a\"", u("f($V)"))
p("both-wrong", LENV, S * "Base.length(v::Union{Vector{My}, Vector{Vector{My}}})::String = \"a\"", u("f($V)"))
# a trait of W's with everything a contract states: a further argument, a default, an operation at the type, the same type twice
FULL = "export Shp, area, scaled, twice, unit, near, Box, bx\n@trait Shp begin\narea(x::Shp)::Float64\nscaled(x::Shp, by::Float64)::Float64\ntwice(x::Shp)::Float64 = 2.0 * area(x)\nunit(::Type{Self})::Float64\nnear(x::Self, y::Self)::Bool\nend\nstruct Box{T}; x::T; end\n" *
    "function area(b::Box{T})::Float64 where {T}\nreturn 1.0\nend\nfunction scaled(b::Box{T}, by::Float64)::Float64 where {T}\nreturn by\nend\nfunction unit(::Type{Box{T}})::Float64 where {T}\nreturn 1.0\nend\nfunction near(a::Box{T}, b::Box{T})::Bool where {T}\nreturn true\nend\n@implement Shp Box{T} where {T}\nfunction bx(x::T)::Box{T} where {T}\nreturn Box{T}(x)\nend\n"
FX = Dict("area" => "area(b)", "scaled" => "scaled(b, 2.0)", "twice" => "twice(b)", "unit" => "unit(typeof(b))", "near" => "near(b, b)")
for (n, op, l, want) in (("area-wrong", "area", "W.area(b::Box{My})::String = \"a\"", :bad), ("area-right", "area", "W.area(b::Box{My})::Float64 = 3.0", :ok),
        ("scaled-wrong", "scaled", "W.scaled(b::Box{My}, by::Float64)::String = \"a\"", :bad), ("scaled-part", "scaled", "W.scaled(b::Box{My}, by::Real)::Float64 = 1.0", :bad),
        ("scaled-aside", "scaled", "W.scaled(b::Box{My}, by::String)::String = by", :bad), ("scaled-right", "scaled", "W.scaled(b::Box{My}, by::Float64)::Float64 = 1.0", :ok),
        ("default-wrong", "twice", "W.twice(b::Box{My})::String = \"a\"", :bad), ("default-right", "twice", "W.twice(b::Box{My})::Float64 = 1.0", :ok),
        ("unit-wrong", "unit", "W.unit(::Type{Box{My}})::String = \"a\"", :bad), ("unit-right", "unit", "W.unit(::Type{Box{My}})::Float64 = 2.0", :ok),
        ("near-wrong", "near", "W.near(a::Box{My}, b::Box{My})::String = \"a\"", :bad), ("near-right", "near", "W.near(a::Box{My}, b::Box{My})::Bool = false", :ok))
    r = op == "near" ? "Bool" : "Float64"
    for (k, x) in (("open", fn("(b::Box{T})::$r where {T}", "return $(op == "unit" ? "unit(Box{T})" : FX[op])")), ("bound", fn("(b::T)::$r where {T <: Shp}", "return $(FX[op])")))
        m("full:$n/$k", WLX, u("h(bx(My(1.0)))"), "W" => FULL, "L" => UW * S * l, "X" => UW * x; want)
    end
end
# the membership is the trait's owner's (716)
W3 = "export Ring\nstruct Ring{T}; items::Vector{T}; end\n" * MK
SZT = "export Sz, sz\n@trait Sz begin\nsz(x::Sz)::Int\nend\n"
T3 = UW * SZT * "function sz(b::Ring{T})::Int where {T}\nreturn length(b.items)\nend\n@implement Sz Ring{T} where {T}\n"
SZX = "using ..W, ..T\n" * fn("(b::Ring{T})::Int where {T}", "return sz(b)")
m("traits-owner", ["W,T,X"], u("h(ring([1, 2]))"), "W" => W3, "T" => T3, "X" => SZX; want = :ok)
T3B = replace(T3, "sz(b::Ring{T})::Int where" => "sz(b::Ring{T}) where")
m("traits-owner-bare", ["W,T,X"], u("h(ring([1, 2]))"), "W" => W3, "T" => T3B, "X" => SZX; want = :ok)
m("traits-owner-bare-wrong", ["W,T,X,L", "W,T,L,X"], u(R1), "W" => W3, "T" => T3B, "X" => SZX, "L" => "using ..W, ..T\n" * S * "T.sz(b::Ring{My})::String = \"a\"")
m("traits-owner-wrong", ["W,T,X,L", "W,T,L,X"], u(R1), "W" => W3, "T" => T3, "X" => SZX, "L" => "using ..W, ..T\n" * S * "T.sz(b::Ring{My})::String = \"a\"")
m("traits-owner-right", ["W,T,X,L", "W,T,L,X"], u(R1), "W" => W3, "T" => T3, "X" => SZX, "L" => "using ..W, ..T\n" * S * "T.sz(b::Ring{My})::Int = 3"; want = :ok)
TV = SZT * "function sz(b::Vector{T})::Int where {T}\nreturn length(b)\nend\n@implement Sz Vector{T} where {T}\n"
TVX = "using ..T\n" * fn("(b::Vector{T})::Int where {T}", "return sz(b)")
m("traits-owner-vector", ["T,X"], u("h([1, 2])"), "T" => TV, "X" => TVX; want = :ok)
m("traits-owner-vector-wrong", ["T,X,L", "T,L,X"], u("h($V)"), "T" => TV, "X" => TVX, "L" => "using ..T\n" * S * "T.sz(b::Vector{My})::String = \"a\"")
# undeclared functions of Julia's at L's type: the consumer's check at the types answers (the review's `sum-addsum`)
SUMW = w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)")
p("undecl-addsum", SUMW, NUM * "Base.add_sum(a::My, b::My)::String = \"s\"", u("f($V)"))
p("undecl-addsum-right", SUMW, NUM * "Base.add_sum(a::My, b::My)::My = a", u("f($V)"); want = :ok)
p("undecl-first", SUMW, NUM * "Base.reduce_first(op::typeof(Base.add_sum), b::My)::String = \"s\"", u("f($V)"))
p("undecl-max", w("(v::Vector{T})::T where {T <: FloatLike}", "maximum(v)"), NUM * "Base.max(a::My, b::My)::Union{My, String} = a.raw < 0.0 ? a : \"s\"", u("f($V)"))
p("undecl-copy-some", w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), S * "Base.copy(v::Vector{My})::Union{Vector{My}, String} = length(v) == 2 ? \"a\" : v", u("f($V)"))
p("undecl-sort-some", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), NUM * "Base.sort!(v::Vector{My})::Union{Vector{My}, String} = length(v) == 2 ? \"a\" : v", u("f($V)"))
p("undecl-reverse-some", w("(v::Vector{T})::T where {T}", "reverse(v)[1]"), S * "Base.reverse(v::Vector{My})::Union{Vector{My}, Vector{String}} = length(v) == 2 ? [\"a\"] : v", u("f($V)"))
p("undecl-show", w("(x::T)::String where {T}", "string(x)"), S * "Base.show(io::IO, x::My)::Nothing = (x.raw == 1.0 ? length(sin(\"a\")) : 0; nothing)", u("f(My(1.0))"))
