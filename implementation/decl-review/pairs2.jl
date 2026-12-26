# decl-review, choice 1: package W (A) passes with a call in, across or outside what Base declares; package L (B) adds a method. U uses both at B's type.
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
OWN = "export Own\nstruct Own; raw::Int; end\n"
VEC(extra = "") = "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)\nfunction Base.getindex(v::Vec{T}, i::Int)::T where {T}\nreturn v.a[i]\nend\n" * extra
STR(extra = "") = "export Str\nstruct Str <: AbstractString; a::String; end\nBase.ncodeunits(s::Str)::Int = ncodeunits(s.a)\nBase.codeunit(s::Str)::Type{UInt8} = UInt8\nBase.codeunit(s::Str, i::Int)::UInt8 = codeunit(s.a, i)\nBase.isvalid(s::Str, i::Int)::Bool = isvalid(s.a, i)\nBase.iterate(s::Str, i::Int = 1)::Union{Nothing, Tuple{Char, Int}} = iterate(s.a, i)\n" * extra
IOB(extra = "") = "export MyIO\nstruct MyIO <: IO; b::IOBuffer; end\nBase.write(io::MyIO, x::UInt8)::Int = write(io.b, x)\nBase.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt)::Int = Int(unsafe_write(io.b, p, n))\n" * extra
WS(body, r, w_ = "T") = "export f\nfunction f(x::T)::$r where {$w_}\nreturn $body\nend\n"
AV(body, r) = "export f\nstruct H{T}; v::AbstractVector{T}; end\nfunction f(h::H{T})::$r where {T}\nv = h.v\nreturn $body\nend\n"
AS(body, r) = "export f\nstruct H; v::AbstractString; end\nfunction f(h::H)::$r\nv = h.v\nreturn $body\nend\n"
IOF(body, r) = "export f\nfunction f(io::IO)::$r\nreturn $body\nend\n"
bad(n, W, L, U) = p(n, W, L, u(U)); right(n, W, L, U) = p(n, W, L, u(U); want = :ok)
# --- in the declared part: B's method breaks it, or keeps it
bad("isempty-vec", AV("isempty(v) ? 1 : 2", "Int"), VEC("Base.isempty(v::Vec{T}) where {T} = missing"), "f(W.H{Int}(Vec([1])))")
bad("isempty-partly", AV("isempty(v) ? 1 : 2", "Int"), VEC(OWN * "Base.isempty(v::Union{Vec{Int}, Own}) = v isa Own ? true : missing"), "f(W.H{Int}(Vec([1])))")
right("isempty-partly-ok", AV("isempty(v) ? 1 : 2", "Int"), VEC(OWN * "Base.isempty(v::Union{Vec{Int}, Own}) = v isa Own ? missing : false"), "f(W.H{Int}(Vec([1])))")
bad("isempty-elem", AV("isempty(v) ? 1 : 2", "Int"), OWN * "Base.isempty(v::Vector{Own})::Int = 1", "f(W.H{Own}([Own(1)]))")
bad("copy-vec", AV("copy(v)[1]", "T"), VEC("Base.copy(v::Vec{T}) where {T} = \"a\""), "f(W.H{Int}(Vec([1])))")
bad("copy-item", AV("copy(v)[1]", "T"), VEC("Base.copy(v::Vec{T}) where {T} = Any[\"a\"]"), "f(W.H{Int}(Vec([1])))")
right("copy-vec-ok", AV("copy(v)[1]", "T"), VEC("function Base.copy(v::Vec{T})::Vec{T} where {T}\nreturn Vec{T}(copy(v.a))\nend"), "f(W.H{Int}(Vec([1])))")
bad("length-str", AS("length(v)", "Int"), STR("Base.length(s::Str)::Int128 = Int128(1)"), "f(W.H(Str(\"ab\")))")
bad("String-str", AS("String(v)", "String"), STR("Base.String(s::Str)::Symbol = :a"), "f(W.H(Str(\"ab\")))")
bad("ncodeunits-str", AS("ncodeunits(v) + 1", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end\nBase.ncodeunits(s::Str)::Float64 = 1.5", "f(W.H(Str(\"ab\")))")
# --- through a callee: B adds no method to the declared function, but to one that Base's method of it calls
bad("copy-similar", AV("copy(v)[1]", "T"), VEC("Base.similar(v::Vec{T}) where {T} = Vector{String}(undef, length(v.a))"), "f(W.H{Int}(Vec([1])))")
bad("copy-similar4", AV("copy(v)[1]", "T"), VEC("Base.similar(v::Vec{T}, ::Type{S}, d::Dims) where {T, S} = [\"a\"]"), "f(W.H{Int}(Vec([1])))")
bad("copy-similar-pass", AV("length(copy(v))", "Int"), VEC("Base.similar(v::Vec{T}) where {T} = [\"a\"]\nBase.copyto!(a::Vector{String}, v::Vec{T}) where {T} = a"), "f(W.H{Int}(Vec([1])))")
bad("isempty-length", AV("isempty(v) ? 1 : 2", "Int"), VEC("Base.length(v::Vec{T}) where {T} = missing"), "f(W.H{Int}(Vec([1])))")
bad("size-none", AV("length(v)", "Int"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end", "f(W.H{Int}(Vec([1])))")
bad("getindex-none", AV("v[1]", "T"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)", "f(W.H{Int}(Vec([1])))")
bad("getindex-wrong", AV("v[1]", "T"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)\nBase.getindex(v::Vec{T}, i::Int) where {T} = \"a\"", "f(W.H{Int}(Vec([1])))")
bad("getindex-one-wrong", AV("v[1]", "T"), VEC("Base.getindex(v::Vec{Int}, i::Int)::String = \"a\""), "f(W.H{Int}(Vec([1])))")
bad("iterate-wrong", "export f\nstruct H{T}; v::AbstractVector{T}; end\nfunction f(h::H{T})::T where {T}\nv = h.v\nfor x in v\nreturn x\nend\nreturn v[1]\nend\n", VEC("Base.iterate(v::Vec{Int}, i::Int = 1) = (\"a\", 2)"), "f(W.H{Int}(Vec([1])))")
bad("str-none", AS("length(v)", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(W.H(Str(\"ab\")))")
bad("str-none-String", AS("String(v)", "String"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(W.H(Str(\"ab\")))")
bad("str-none-isempty", AS("isempty(v) ? 1 : 2", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(W.H(Str(\"ab\")))")
right("str-ok", AS("length(v) + ncodeunits(v) + length(String(v))", "Int"), STR(), "f(W.H(Str(\"ab\")))")

# an IO's operation, or a number's, by a right method of B: is it the same in both orders?
for (n, b, r, mL) in (("haskey", "haskey(io, :k) ? 1 : 2", "Int", "Base.haskey(io::MyIO, @nospecialize(k))::Bool = false"), ("haskey-sym", "haskey(io, :k) ? 1 : 2", "Int", "Base.haskey(io::MyIO, k::Symbol)::Bool = false"),
                      ("get-bool", "get(io, :compact, false) ? 1 : 2", "Int", "Base.get(io::MyIO, k::Symbol, d::Bool)::Bool = d"), ("get-untyped", "get(io, :compact, false) ? 1 : 2", "Int", "Base.get(io::MyIO, @nospecialize(k), @nospecialize(d)) = d"),
                      ("get-type", "get(io, :typeinfo, Any)", "Type", "Base.get(io::MyIO, k::Symbol, d::Type)::Type = d"), ("displaysize", "displaysize(io)[1]", "Int", "Base.displaysize(io::MyIO)::Tuple{Int, Int} = (1, 2)"),
                      ("read", "read(io, UInt8) == 0x01 ? 1 : 2", "Int", "Base.read(io::MyIO, ::Type{UInt8})::UInt8 = 0x01"))
    right("io-$n", IOF(b, r), IOB(mL), "f(MyIO(IOBuffer()))")
end
# B's method partly over the declared signature
for (n, mL) in (("nothing", "return nothing"), ("one", "return 1"), ("string", "return \"a\""), ("vec", "return [d]"), ("d", "return d"))
    bad("iopart-$n", IOF("get(io, :compact, false) ? 1 : 2", "Int"), IOB("function Base.get(io::MyIO, k::Symbol, d::D) where {D}\n$mL\nend"), "f(MyIO(IOBuffer()))")
end
bad("part-copy", AV("copy(v)[1]", "T"), VEC("Base.copy(v::Union{Vec{T}, Tuple{Vec{T}}}) where {T} = Any[1]"), "f(W.H{Int}(Vec([1])))")
bad("part-string", WS("String(string(x))", "String"), OWN * "Base.string(x::Own, xs::Int...)::Int = 1", "f(Own(1))")
bad("part-kw", WS("String(string(x))", "String"), OWN * "Base.string(x::Own; a::Int = 1)::Int = 1", "f(Own(1))")
right("vec-ok", AV("length(copy(v)) + (isempty(v) ? 1 : 2)", "Int"), VEC(), "f(W.H{Int}(Vec([1])))")
