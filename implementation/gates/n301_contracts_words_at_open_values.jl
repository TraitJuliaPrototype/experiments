# Gate (stage ode, E-987, findings 919 and 920; traits §4.4, §14.1): what a trait's contract states is what a call of its operation has.
# 919: an operation of package A's trait, called by package B at B's own member of it, over an open parameter: typed by the contract, which B's
# own check holds the member to. 920: an operation whose result names the member beside another type, `::Union{Self, Float64}`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n301_contracts_words_at_open_values.jl
include("ode_programs.jl")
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
wrong("the wider result taken for the member's", "W", r".", [WEIGHT, "W" => "export half\nhalf(x::T)::T where {T <: Weight} = 0.5 * x"])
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
wrong("a variable's the same", "A", r".", ["A" => STEPS * "after(s::S)::Float64 where {S <: Step} = (x = following(s); x === nothing ? 0.0 : x)"])
# A `Callable`'s signature is a contract too (finding 925): a value known by its `Callable` alone, a field's or an asserted one, is held to its
# signature where it is called, as an argument's box is; at the code's variables as at known types.
const KEPT = """
export e, Cb, Tc, Fc
struct Cb; f::Any; end
struct Fc; f::Callable{Tuple{Int},Bool}; end
struct Tc{T}; f::Callable{Tuple{T},Bool}; end
"""
right("a function kept, called at its signature", ["P" => KEPT * "e(cb::Cb) = (c = cb.f::Callable{Tuple{Int},Bool}; c(1))"], "e(Cb((x::Int) -> x > 0))")
right("a field's at a variable", ["P" => KEPT * "e(c::Tc{T}, v::Vector{T}) where {T} = c.f(v[1])"], "e(Tc{Int}((x::Int) -> x > 0), [1])")
right("asserted at a variable", ["P" => KEPT * "e(c::Cb, v::Vector{T}) where {T} = (c.f::Callable{Tuple{T},Bool})(v[1])"], "e(Cb((x::Int) -> x > 0), [1])")
for (n, c) in ["a field's, called at another type" => "e(c::Fc) = c.f(\"a\")", "a field's, called with one argument more" => "e(c::Fc) = c.f(1, 2)",
               "an asserted one" => "e(c::Cb) = (g = c.f::Callable{Tuple{Int},Bool}; g(\"a\"))",
               "on one branch only" => "e(c::Cb, b::Bool) = (g = c.f::Callable{Tuple{Int},Bool}; b ? g(1) : g(\"a\"))",
               "a field's at a variable, called at a number" => "e(c::Tc{T}, v::Vector{T}) where {T} = c.f(1)",
               "a field's at a variable, called at another variable" => "e(c::Tc{T}, v::Vector{S}) where {T,S} = c.f(v[1])",
               "asserted at a variable, called at a number" => "e(c::Cb, v::Vector{T}) where {T} = (c.f::Callable{Tuple{T},Bool})(1)"]
    wrong(n, "P", r"outside its Callable", ["P" => KEPT * c])
end
done("n301_contracts_words_at_open_values")
