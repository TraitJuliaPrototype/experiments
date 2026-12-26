# Gate (stage ode, E-987, findings 919 and 920; traits §4.4, §14.1): what a trait's contract states is what a call of its operation has.
# 919: an operation of package A's trait, called by package B at B's own member of it, over an open parameter: typed by the contract, which B's
# own check holds the member to. 920: an operation whose result names the member beside another type, `::Union{Self, Float64}`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n301_contracts_words_at_open_values.jl
include(joinpath(@__DIR__, "..", "ode", "programs.jl"))
const SERIES = "A" => """
export Series, stamps, value
@trait Series{T} begin
    stamps(s::Series{T})::Vector{Float64}
    value(s::Series{T}, k::Int)::T
end
"""
right("own member", [SERIES, "B" => """
import ..A: stamps, value
export Rec, firststamp, whole
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.v[k]
end
firststamp(s::Rec)::Float64 = stamps(s)[1]
function whole(s::Rec{T})::Vector{T} where {T}
    out = T[]
    for k in eachindex(stamps(s)); push!(out, value(s, k)); end
    return out
end
"""], "firststamp(Rec{Int}([1.5], [3])) == 1.5 && whole(Rec{String}([1.0], [\"a\"])) == [\"a\"]")
wrong("a member whose operation returns another type", "B", r"value|contract|stamps", [SERIES, "B" => """
import ..A: stamps, value
export Rec, lastvalue
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; w::Vector{String}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.w[k]
end
lastvalue(s::Rec{T}, v::Vector{T}) where {T} = (v[1] = value(s, 1); nothing)
"""])
wrong("an operation the member has none of", "B", r"stamps|value", [SERIES, "B" => """
import ..A: stamps, value
export Rec, firststamp
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
firststamp(s::Rec)::Float64 = stamps(s)[1]
"""])
wrong("the operation's result taken for more than the contract says", "B", r"\+", [SERIES, "B" => """
import ..A: stamps, value
export Rec, twice
struct Rec{T}; t::Vector{Float64}; v::Vector{T}; end
@implement Series{T} Rec{T} where {T} begin
    stamps(s) = s.t
    value(s, k) = s.v[k]
end
twice(s::Rec{T}) where {T} = value(s, 1) + value(s, 1)
"""])

const WEIGHT = "A" => """
export Weight, amount, axpy!, spread, next_of, scaled
@trait Weight begin
    Base.:+(a::Weight, b::Self)::Self
    Base.:+(a::Weight, b::Float64)::Union{Self, Float64}
    Base.:+(b::Float64, a::Weight)::Union{Self, Float64}
    Base.:*(x::Float64, a::Weight)::Union{Self, Float64}
    Base.convert(::Type{Self}, x::Float64)::Self
    amount(a::Weight)::Float64
end
amount(x::Float64) = x
@implement Weight Float64
function axpy!(y::Vector{T}, a::Float64, x::Vector{T})::Nothing where {T <: Weight}
    for i in eachindex(y); y[i] = y[i] + a * (0.5 * x[i] + a * x[i]); end
    return nothing
end
spread(x::T) where {T <: Weight} = amount(0.5 * x) + amount(x)
"""
const GRAMS = "B" => """
import ..A: amount
export Gram
struct Gram; x::Float64; end
Base.:+(a::Gram, b::Gram) = Gram(a.x + b.x)
Base.:+(a::Gram, b::Float64) = Gram(a.x + b)
Base.:+(b::Float64, a::Gram) = Gram(a.x + b)
Base.:*(x::Float64, a::Gram) = Gram(x * a.x)
Base.convert(::Type{Gram}, x::Float64) = Gram(x)
amount(a::Gram) = a.x
@implement Weight Gram
"""
right("a number of A's trait, B's member", [WEIGHT, GRAMS], "let y = [Gram(1.0)], z = [1.0]
    axpy!(y, 2.0, [Gram(1.0)]); axpy!(z, 2.0, [1.0])
    y[1].x == 6.0 && z[1] == 6.0 && spread(Gram(2.0)) == 3.0
end")
wrong("a member whose product is a text", "B", r"\*|Weight", [WEIGHT, "B" => replace(GRAMS[2], "Gram(x * a.x)" => "\"a\"")])
# (the contract says how a `Float64` is made a member, and not how a member is made a `Float64`)
right("the wider result made the member's by the contract's `convert`", [WEIGHT, "W" => "export half\n(half(x::T)::T) where {T <: Weight} = 0.5 * x"], "half(2.0) == 1.0")
wrong("the wider result taken for a number", "W", r"convert", [WEIGHT, "W" => "export half\n(half(x::T)::Float64) where {T <: Weight} = 0.5 * x"])
wrong("the same stored in a vector of texts", "W", r"convert|setindex!", [WEIGHT, "W" => "export half!\nhalf!(v::Vector{String}, x::T) where {T <: Weight} = (v[1] = 0.5 * x; nothing)"])
# (the only member in the session answers a `Float64`; another package's need not)
const STEPS = """
export Step, following, after
@trait Step begin; following(s::Step)::Union{Nothing, Self}; end
following(s::Float64) = s
@implement Step Float64
"""
right("some member, or nothing", ["A" => STEPS * "after(s::Step)::Union{Nothing, Step} = following(s)", "B" => """
import ..A: following
export Day
struct Day; n::Int; end
following(d::Day) = d.n > 6 ? nothing : Day(d.n + 1)
@implement Step Day
"""], "after(Day(1)) === Day(2) && after(Day(7)) === nothing")
wrong("a box's result taken for the one member's", "A", r".", ["A" => STEPS * "after(s::Step)::Float64 = (x = following(s); x === nothing ? 0.0 : x)"])
wrong("a variable's the same", "A", r".", ["A" => STEPS * "(after(s::S)::Float64) where {S <: Step} = (x = following(s); x === nothing ? 0.0 : x)"])
# A `Callable`'s signature is a contract too (finding 925): a value known by its `Callable` alone, a field's or an asserted one, is held to its
# signature where it is called, as an argument's box is; at the code's variables as at known types.
const KEPT = """
export e, Tc, Fc
struct Cb; f::Any; end
struct Fc; f::Callable{Tuple{Int},Bool}; end
struct Tc{T}; f::Callable{Tuple{T},Bool}; end
"""
right("a function kept, called at its signature", ["P" => KEPT * "e(cb::Cb) = (c = cb.f::Callable{Tuple{Int},Bool}; c(1))"], "e(P.Cb((x::Int) -> x > 0))")
right("a field's at a variable", ["P" => KEPT * "e(c::Tc{T}, v::Vector{T}) where {T} = c.f(v[1])"], "e(Tc{Int}((x::Int) -> x > 0), [1])")
right("asserted at a variable", ["P" => KEPT * "e(c::Cb, v::Vector{T}) where {T} = (c.f::Callable{Tuple{T},Bool})(v[1])"], "e(P.Cb((x::Int) -> x > 0), [1])")
for (n, c) in ["a field's, called at another type" => "e(c::Fc) = c.f(\"a\")", "a field's, called with one argument more" => "e(c::Fc) = c.f(1, 2)",
               "an asserted one" => "e(c::Cb) = (g = c.f::Callable{Tuple{Int},Bool}; g(\"a\"))",
               "on one branch only" => "e(c::Cb, b::Bool) = (g = c.f::Callable{Tuple{Int},Bool}; b ? g(1) : g(\"a\"))",
               "a field's at a variable, called at a number" => "e(c::Tc{T}, v::Vector{T}) where {T} = c.f(1)",
               "a field's at a variable, called at another variable" => "e(c::Tc{T}, v::Vector{S}) where {T,S} = c.f(v[1])",
               "asserted at a variable, called at a number" => "e(c::Cb, v::Vector{T}) where {T} = (c.f::Callable{Tuple{T},Bool})(1)"]
    wrong(n, "P", r"outside its Callable", ["P" => KEPT * c])
end
# An operation of Julia's at the module's own member is the module's own method, whose result says more than the contract's
const RING = """
export Mx, sq
struct Mx{T <: FloatLike}; v::T; end
Base.:+(a::Mx{T}, b::Mx{T}) where {T <: FloatLike} = Mx{T}(a.v + b.v)
Base.:-(a::Mx{T}, b::Mx{T}) where {T <: FloatLike} = Mx{T}(a.v - b.v)
Base.:*(a::Mx{T}, b::Mx{T}) where {T <: FloatLike} = Mx{T}(a.v * b.v)
Base.zero(::Type{Mx{T}}) where {T <: FloatLike} = Mx{T}(zero(T))
Base.one(::Type{Mx{T}}) where {T <: FloatLike} = Mx{T}(one(zero(T)))
(Base.zero(a::Mx{T})::Mx{T}) where {T <: FloatLike} = zero(typeof(a))
(Base.one(a::Mx{T})::Mx{T}) where {T <: FloatLike} = one(typeof(a))
Base.convert(::Type{Mx{T}}, n::Int) where {T <: FloatLike} = Mx{T}(oftype(zero(T), n))
Base.oftype(a::Mx{T}, n::Int) where {T <: FloatLike} = Mx{T}(oftype(a.v, n))
@implement Arithmetic Mx{T} where {T <: FloatLike}
"""
right("an own member's `one` times itself", ["P" => RING * "(sq(a::Mx{T})::Mx{T}) where {T <: FloatLike} = one(a) * a"], "sq(Mx(2.0)).v == 2.0")
wrong("an own member's `one` times a text", "P", r"no method", ["P" => RING * "sq(a::Mx{T}) where {T <: FloatLike} = one(a) * \"b\""])
right("Julia's `sum` and `sort` of a number known by its trait", ["P" => "export s\ns(v::Vector{T}, m::T) where {T <: FloatLike} = sum(x -> abs2(x - m), sort(v))"], "s([2.0, 1.0], 1.0) == 1.0")
# A member of a trait tested against that trait, or the one above it, at other parameters is a member of both where the test holds
const TWICE = """
export Ca, Ev, Rx, Rf, f, cs, es
@trait Ca{T} begin; ck(x::Ca{T}, y::T)::Bool; end
@trait Ev{T} <: Ca{T} begin; cf(x::Ev{T}, y::T)::Float64; end
struct Rx; n::Float64; end
struct Rf; n::Float64; end
ck(x::Rx, y::Int) = y > x.n
ck(x::Rf, y::Float64) = y > x.n
@implement Ca{Int} Rx
@implement Ca{Float64} Rf
k1(v::Vector{Ev{T}}, x::Ev{T}) where {T} = (push!(v, x); nothing)
k2(v::Vector{Ca{T}}, x::Ca{T}) where {T} = (push!(v, x); nothing)
g(v::Vector{Ev{T}}, w::Vector{Ca{T}}, x) where {T} = (x isa Ev{T} && return k1(v, x); x isa Ca{T} && return k2(w, x); nothing)
cs() = Ca{Float64}[]
es() = Ev{Float64}[]
"""
for ((n, xs, k), F) in [("the same trait's", "Ca{Float64}[Rf(1.0)]", 1) => "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, xs::Vector{Ca{T}}) where {T} = (for x in xs; g(v, w, x); end; length(w))",
               ("at a known type", "Ca{Int}[Rx(1.0)]", 0) => "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, xs::Vector{Ca{Int}}) = (for x in xs; g(v, w, x); end; length(w))"]
    right("tested against a second trait, $n", ["P" => TWICE * F], "f(es(), cs(), $xs) == $k")
end
for (n, F) in ["the one below" => "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, xs::Vector{Ev{T}}) where {T} = (for x in xs; g(v, w, x); end; length(w))",
               "the one below, at a known type" => "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, xs::Vector{Ev{Int}}) = (for x in xs; g(v, w, x); end; length(w))"]
    right("tested against a second trait, $n", ["P" => TWICE * F * "\nexport ei\nei() = Ev{Int}[]"], "f(es(), cs(), ei()) == 0")
end
wrong("kept in the other trait's vector", "P", r"no method|dispatch", ["P" => TWICE * "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, x::Ca{T}) where {T} = (x isa Ca{Float64} && return k1(v, x); nothing)"])
wrong("kept where the test failed", "P", r"no method|dispatch", ["P" => TWICE * "f(v::Vector{Ev{Float64}}, w::Vector{Ca{Float64}}, x::Ca{T}) where {T} = (x isa Ca{Float64} || return k2(w, x); nothing)"])
# A function kept without a signature, asserted at one: it is known by the one asserted
const KEPTFN = """
export Kp, e
struct Kp; f::Callable; end
raw(k::Kp) = k.f
boxed(f, x::T) where {T} = Dynamic{Callable{Tuple{T},T}}(f::Callable{Tuple{T},T})
"""
right("a function kept without a signature, asserted at one", ["P" => KEPTFN * "e(k::Kp, x::Int) = boxed(raw(k), x)(x)"], "e(Kp(x -> x + 1), 1) == 2")
right("a function given without a signature, asserted at one", ["P" => KEPTFN * "e(k::Callable, x::Int) = boxed(k, x)(x)"], "e(x -> x + 1, 1) == 2")
wrong("a function kept, asserted at one signature and called at another", "P", r"outside its Callable", ["P" => KEPTFN * "e(k::Kp, x::Int) = boxed(raw(k), x)(\"a\")"])
# A function boxed at two signatures is read at one after the other: the second, at a deeper type, is no recursion of the first
const TWOSIGS = """
export e
struct Pt; k::Int; end
@implement Callable Pt
(r::Pt)(x) = count_(r, x)
count_(r::Pt, x::Vector) = many(x) + r.k
many(x::Vector) = length(x)
e(x::Int) = (f = Dynamic{All{Callable{Tuple{Vector{Int}}, Int}, Callable{Tuple{Vector{Vector{Vector{Int}}}}, Int}}}(Pt(x)); f([1, 2])::Int)
"""
right("a function at two signatures", ["P" => TWOSIGS], "e(3) == 5")
wrong("the second signature's result another", "P", r"returns", ["P" => TWOSIGS * "many(x::Vector{Vector{Vector{Int}}}) = \"a\"\ncount_(r::Pt, x::Vector{Vector{Vector{Int}}}) = many(x)"])
wrong("a box of a struct with a call method that does not declare `Callable`", "P", r"Callable", ["P" => replace(TWOSIGS, "@implement Callable Pt\n" => "")])
# A member that is callable besides, given to a function of another package's: at the trait it calls nothing
const TRAJ = """
export Tj, comp, each
@trait Tj{T} begin
    tm(s::Tj{T})::Vector{T}
    st(s::Tj{T}, k::Int)::Vector{T}
end
(comp(s::Tj{T}, i::Int)::Vector{T}) where {T} = T[st(s, k)[i] for k in eachindex(tm(s))]
(each(f::Callable{Tuple{T}, T}, v::Vector{T})::Vector{T}) where {T} = T[f(x) for x in v]
"""
const SOL = """
export Sl, row
struct Sl{T, P}; t::Vector{T}; u::Vector{Vector{T}}; p::P; end
A.tm(s::Sl{T}) where {T} = getfield(s, :t)
A.st(s::Sl{T}, k::Int) where {T} = getfield(s, :u)[k]
@implement Tj{T} Sl{T, P} where {T, P}
((s::Sl{T, P})(k::Int)::Vector{T}) where {T, P} = getfield(s, :u)[k]
"""
right("a callable member given to another package's function of its trait", ["A" => TRAJ, "S" => SOL * "Base.getindex(s::Sl, i::Int, ::Colon) = comp(s, i)"], "Sl([1.0, 2.0], [[1.0], [3.0]], 1)[1, :] == [1.0, 3.0]")
right("the same, its result stated", ["A" => TRAJ, "S" => SOL * "(row(s::Sl{T})::Vector{T}) where {T} = comp(s, 1)"], "row(Sl([1.0, 2.0], [[1.0], [3.0]], 1)) == [1.0, 3.0]")
wrong("the same, its result taken for another", "S", r"no method|dispatch", ["A" => TRAJ, "S" => SOL * "row(s::Sl{T}) where {T} = push!(comp(s, 1), \"a\")"])
wrong("a callable member given where its call is asked at another type", "S", r"no method|undeclared function", ["A" => TRAJ, "S" => SOL * "row(s::Sl{T}) where {T} = each(s, getfield(s, :t))"])
# A store into a field by its name runs that field's conversion, and no other field's
const STORE = """
export Ax, Hx, store!, hx
struct Ax; x::Int; end
mutable struct Hx; n::Int; a::Ax; v::Vector{Int}; w::Vector{Ax}; end
hx() = Hx(1, Ax(1), Int[], Ax[])
"""
right("a store that converts a vector", ["P" => STORE * "store!(h::Hx, v::Vector{Float64}) = (h.v = v; h)"], "store!(hx(), [1.0]).v == [1]")
right("a store by a conversion of the module's own", ["P" => STORE * "Base.convert(::Type{Ax}, x::Float64) = Ax(Int(x))\nstore!(h::Hx, v::Vector{Float64}) = (h.w = v; h)"], "store!(hx(), [1.0]).w == [Ax(1)]")
wrong("a store whose items no method converts", "P", r"no method", ["P" => STORE * "store!(h::Hx, v::Vector{Float64}) = (h.w = v; h)"])
wrong("a store of a text", "P", r"no method|convert", ["P" => STORE * "store!(h::Hx, s::String) = (h.n = s; h)"])
# The joint methods that two traits stating one operation need (traits §6.3): each forwards to the member, as the two traits' own do.
# (Late: each program's trait states Base's `+` for `Float64`, so later programs' would tie with it)
const JOINT = raw"""
export St, half, T3
@trait St begin
    Base.:-(a::St, b::Self)::Self
    Base.:+(a::St, h::Float64)::Union{Self, Float64}
    Base.:+(h::Float64, a::St)::Union{Self, Float64}
    Base.:/(a::St, h::Float64)::Union{Self, Float64}
end
(half(x::T)::Union{T, Float64}) where {T <: St} = x / 2.0
"""
const LOOP = raw"""
for K in (Dynamic, Compiled)
    @eval Base.:-(a::$K{<:All{FloatLike, St}}, b::Float64) = unwrap(a) - b
    @eval Base.:+(a::$K{<:All{FloatLike, St}}, h::Float64) = unwrap(a) + h
    @eval Base.:/(a::$K{<:All{FloatLike, St}}, h::Float64) = unwrap(a) / h
    @eval Base.:+(h::Float64, a::$K{<:All{FloatLike, St}}) = h + unwrap(a)
end
"""
const MEMBERS = "@implement St Float64\n@implement St Float32\n"
right("the joint methods of two traits that state one operation", ["P" => JOINT * LOOP * MEMBERS], "half(3.0) == 1.5 && half(3f0) == 1.5")
wrong("one that returns another value", "P", r"contract|result|outside", ["P" => JOINT * LOOP * "Base.:/(a::Dynamic{<:All{FloatLike, St}}, h::Float64) = \"a\"\n" * MEMBERS])
wrong("one that calls another function", "P", r"contract|result|outside|no method", ["P" => JOINT * replace(LOOP, "unwrap(a) / h" => "string(unwrap(a))") * MEMBERS])
wrong("one that forwards with another argument", "P", r"contract|result|outside|no method", ["P" => JOINT * replace(LOOP, "unwrap(a) / h" => "unwrap(a) / \"b\"") * MEMBERS])
wrong("a kept value that adds a text", "P", r"no method", ["P" => JOINT * LOOP * "export g\ng(a::Dynamic{<:St}) = unwrap(a) + \"b\"\n" * MEMBERS])
# A plain package's method of a Base operation that a trait of another package states: at its own type it is its owner's to define; one that
# would run in place of the wrapper's forwarding is refused. (Last: a package checked before asks its verdict again at them)
module PlusTrait
using TraitWorld
@trait Nm begin
    Base.:+(a::Nm, b::Self)::Self
    Base.:/(a::Nm, h::Float64)::Self
end
struct V; x::Float64; end
Base.:+(a::V, b::V) = V(a.x + b.x)
Base.:/(a::V, h::Float64) = V(a.x / h)
@implement Nm V
end
module PlusPlain
struct T; end
end
defines(ex) = try Core.eval(Main, ex); true catch; false end
holds(name, x::Bool) = (COUNT[] += 1; x || fail(name, "it does not hold"); nothing)
holds("a plain package's `+(::Any, x::Own)` beside the trait", defines(:(Base.:+(::Any, ::PlusPlain.T) = 1)) && Base.invokelatest(+, 1, PlusPlain.T()) == 1)
holds("its `/(::Any, x::Own)` beside the trait", defines(:(Base.:/(::Any, ::PlusPlain.T) = 2)) && Base.invokelatest(/, 1, PlusPlain.T()) == 2)
holds("one that takes the stated argument too must be refused", !defines(:(Base.:/(a::Any, b::Union{Float64, PlusPlain.T}) = 1)))
holds("one at the wrapper and the stated argument must be refused", !defines(:(Base.:/(a::Compiled{PlusTrait.V}, b::Float64) = 1)))
holds("one at the wrapper and the member must be refused", !defines(:(Base.:+(a::Compiled{PlusTrait.V}, b::PlusTrait.V) = 1)))
done("n301_contracts_words_at_open_values")
