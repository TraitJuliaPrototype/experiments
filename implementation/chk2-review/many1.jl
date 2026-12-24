include(joinpath(@__DIR__, "parts_of.jl"))
WLX = ["W,L,X", "W,X,L"]
# a family of W, a member's method by L at Ring{My}, a generic user X that rests on the contract at Ring{T} (rule 3)
XI = "using ..W\nexport h\nfunction h(b::Ring{T})::Int where {T}\nn = 0\ny = iterate(b)\nwhile y !== nothing\nn += y[2]\ny = iterate(b, y[2])\nend\nreturn n\nend\n"
m("ring-iterate", WLX, u("h(Ring{My}($V))"), "W" => RW, "L" => "using ..W\n" * S * "Base.iterate(b::Ring{My})::String = \"a\"", "X" => XI)
m("ring-iterate-right", WLX, u("h(Ring{My}($V))"), "W" => RW, "L" => "using ..W\n" * S * "Base.iterate(b::Ring{My})::Union{Nothing, Tuple{My, Int}} = nothing", "X" => XI; want = :ok)
m("ring-length", WLX, u("h(Ring{My}($V))"), "W" => RW, "L" => "using ..W\n" * S * "Base.length(b::Ring{My})::String = \"a\"", "X" => "using ..W\nexport h\nfunction h(b::Ring{T})::Int where {T}\nreturn length(b)\nend\n")
m("ring-any", WLX, u("h(Ring{My}($V))"), "W" => RW, "L" => "using ..W\n" * S * "Base.any(f::Function, b::Ring{My})::String = \"a\"", "X" => "using ..W\nexport h\nfunction h(b::Ring{T})::Bool where {T}\nreturn any(x -> x === x, b)\nend\n")
m("ring-any-right", WLX, u("h(Ring{My}($V))"), "W" => RW, "L" => "using ..W\n" * S * "Base.any(f::Function, b::Ring{My})::Bool = true", "X" => "using ..W\nexport h\nfunction h(b::Ring{T})::Bool where {T}\nreturn any(x -> x === x, b)\nend\n"; want = :ok)
# the same at a box of the trait: L's method at Julia's container
BOX = "export f\nfunction f(v::Iterable{T})::Int where {T}\nn = 0\nfor x in v\nn += 1\nend\nreturn n\nend\n"
m("box-iterate", ["W,L", "L,W"], u("f($V)"), "W" => BOX, "L" => S * "Base.iterate(v::Vector{My})::String = \"no pair\"")
m("box-iterate-used", ["W,L"], u("f($V)"), "W" => BOX, "L" => S * "const N = f\n" * "Base.iterate(v::Vector{My})::String = \"no pair\"")
# W's own exported function without a declared result, with L's method at My
OWN = "export f, scale\nscale(x::T) where {T} = x\nfunction f(v::Vector{T})::T where {T}\nreturn scale(v[1])\nend\n"
m("own-undeclared", ["W,L"], u("f($V)"), "W" => OWN, "L" => "using ..W\n" * S * "W.scale(x::My)::String = \"a\"")
m("own-undeclared-right", ["W,L"], u("f($V)"), "W" => OWN, "L" => "using ..W\n" * S * "W.scale(x::My)::My = x"; want = :ok)
m("own-undeclared-X", WLX, u("h($V)"), "W" => OWN, "L" => "using ..W\n" * S * "W.scale(x::My)::String = \"a\"", "X" => "using ..W\nexport h\nfunction h(v::Vector{T})::Bool where {T}\nreturn any(x -> scale(x) === x, v)\nend\n")
# Julia's code, reached: the wrong method raises at some values only (a consumer at the type sees no certain raise)
ANY = w("(v::Vector{T})::Bool where {T}", "any(x -> x === x, v)")
m("any-iterate-some", ["W,L", "L,W"], u("f($V)"), "W" => ANY, "L" => S * "Base.iterate(v::Vector{My})::Union{Nothing, String, Tuple{My, Int}} = length(v) == 2 ? \"no pair\" : length(v) == 0 ? nothing : (v[1], 2)")
m("any-iterate-wide", ["W,L", "L,W"], u("f($V)"), "W" => ANY, "L" => S * "Base.iterate(v::Vector{My})::Any = isempty(v) ? nothing : (v[1], 2)")
m("any-iterate-pairs", ["W,L", "L,W"], u("f($V)"), "W" => ANY, "L" => S * "Base.iterate(v::Vector{My})::Union{Nothing, Tuple{My, String}} = isempty(v) ? nothing : (v[1], \"a\")")
m("any-iterate-elem", ["W,L", "L,W"], u("f($V)"), "W" => w("(v::Vector{T})::Bool where {T <: FloatLike}", "any(x -> x < zero(T), v)"), "L" => NUM * "Base.iterate(v::Vector{My})::Union{Nothing, Tuple{String, Int}} = isempty(v) ? nothing : (\"a\", 2)")
m("any-iterate-G", ["W,L,G", "L,G,W", "W,G,L"][[1, 3]], u("g($V)"), "W" => ANY, "L" => S * "Base.iterate(v::Vector{My})::String = \"no pair\"", "G" => "using ..W\nexport g\nfunction g(v::Vector{T})::Bool where {T}\nreturn f(v)\nend\n")
# right methods of common kinds: does W keep its pass, does L load?
GB = "(v::Vector{T})::"
for (n, wf, lm) in (
    ("sum", w("(v::Vector{T})::T where {T <: FloatLike}", "sum(v)"), "Base.sum(v::Vector{My})::My = v[1]"),
    ("sort!", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "sort(v)"), "Base.sort!(v::Vector{My})::Vector{My} = v"),
    ("sort!-own", w("(v::Vector{T})::Nothing where {T <: FloatLike}", "(sort!(v); nothing)"), "Base.sort!(v::Vector{My})::Vector{My} = v"),
    ("maximum", w("(v::Vector{T})::T where {T <: FloatLike}", "maximum(v)"), "Base.maximum(v::Vector{My})::My = v[1]"),
    ("copyto!", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "copy(v)"), "Base.copyto!(a::Vector{My}, b::Vector{My})::Vector{My} = a"),
    ("similar", w("(v::Vector{T})::Vector{T} where {T <: FloatLike}", "reverse(v)"), "Base.similar(v::Vector{My})::Vector{My} = My[v[1], v[1]]"),
    ("any", w("(v::Vector{T})::Bool where {T <: FloatLike}", "any(x -> x < x, v)"), "Base.any(f::Function, v::Vector{My})::Bool = false"),
    ("sin", w("(x::T)::T where {T <: AbstractFloat}", "x"), "Base.sin(x::My)::My = x"),
    ("clamp", w("(v::Vector{T})::T where {T <: FloatLike}", "clamp(v[1], v[1], v[1])"), "Base.clamp(x::My, y::My, z::My)::My = x"),
    ("show", w("(v::Vector{T})::String where {T <: FloatLike}", "string(v[1])"), "Base.show(io::IO, x::My)::Nothing = print(io, \"My\")"),
    ("prod", w("(v::Vector{T})::T where {T <: FloatLike}", "prod(v)"), "Base.prod(v::Vector{My})::My = v[1]"))
    m("right-" * n, ["W,L", "L,W"], u(n == "sin" ? "f(1.0)" : "f($V)"), "W" => wf, "L" => NUM * lm; want = :ok)
end
# two owners' methods that meet, at a call W makes at two variables
MIX = w("(x::T, y::R)::Bool where {T <: FloatLike, R <: FloatLike}", "x == y")
NUM2 = replace(NUM, "My" => "Yo")
m("two-owners", ["W,L,M", "L,M,W"], u("f(My(1.0), Yo(1.0))"), "W" => MIX, "L" => NUM * "Base.:(==)(x::My, y::Real)::Bool = true", "M" => NUM2 * "Base.:(==)(x::Real, y::Yo)::Bool = true")
m("two-owners-none", ["W,L,M", "L,M,W"], u("f(My(1.0), Yo(1.0))"), "W" => MIX, "L" => NUM, "M" => NUM2)
# promotion of an own number
m("promote", ["W,L", "L,W"], u("f(My(1.0))"), "W" => w("(x::T)::Bool where {T <: FloatLike}", "x == 1.0"), "L" => NUM * "Base.promote_rule(::Type{My}, ::Type{Float32}) = String")
