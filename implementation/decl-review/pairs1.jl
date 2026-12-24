# decl-review, choice 1: package W (A) passes with a call in, across or outside what Base declares; package L (B) adds a method. U uses both at B's type.
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
OWN = "export Own\nstruct Own; raw::Int; end\n"
VEC(extra = "") = "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)\nfunction Base.getindex(v::Vec{T}, i::Int)::T where {T}\nreturn v.a[i]\nend\n" * extra
STR(extra = "") = "export Str\nstruct Str <: AbstractString; a::String; end\nBase.ncodeunits(s::Str)::Int = ncodeunits(s.a)\nBase.codeunit(s::Str)::Type{UInt8} = UInt8\nBase.codeunit(s::Str, i::Int)::UInt8 = codeunit(s.a, i)\nBase.isvalid(s::Str, i::Int)::Bool = isvalid(s.a, i)\nBase.iterate(s::Str, i::Int = 1)::Union{Nothing, Tuple{Char, Int}} = iterate(s.a, i)\n" * extra
IOB(extra = "") = "export MyIO\nstruct MyIO <: IO; b::IOBuffer; end\nBase.write(io::MyIO, x::UInt8)::Int = write(io.b, x)\nBase.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt)::Int = Int(unsafe_write(io.b, p, n))\n" * extra
WS(body, r, w_ = "T") = "export f\nfunction f(x::T)::$r where {$w_}\nreturn $body\nend\n"
AV(body, r) = "export f\nfunction f(v::P)::$r where {T, P <: AbstractVector{T}}\nreturn $body\nend\n"
AS(body, r) = "export f\nfunction f(v::P)::$r where {P <: AbstractString}\nreturn $body\nend\n"
IOF(body, r) = "export f\nfunction f(io::IO)::$r\nreturn $body\nend\n"
bad(n, W, L, U) = p(n, W, L, u(U)); right(n, W, L, U) = p(n, W, L, u(U); want = :ok)
# --- in the declared part: B's method breaks it, or keeps it
bad("string-int", WS("String(string(x))", "String"), OWN * "Base.string(x::Own)::Int = 1", "f(Own(1))")
right("string-ok", WS("String(string(x))", "String"), OWN * "Base.string(x::Own)::String = \"o\"", "f(Own(1))")
right("string-sub", WS("String(string(x))", "String"), OWN * "Base.string(x::Own)::SubString{String} = SubString(\"ab\", 1, 1)", "f(Own(1))")
bad("string-any", WS("String(string(x))", "String"), OWN * "Base.string(x::Own)::Any = x.raw", "f(Own(1))")
bad("string-union", WS("String(string(x))", "String"), OWN * "Base.string(x::Union{Own, Vector{Own}})::Union{Int, String} = x isa Own ? 1 : \"a\"", "f(Own(1))")
bad("isempty-vec", AV("isempty(v) ? 1 : 2", "Int"), VEC("Base.isempty(v::Vec{T}) where {T} = missing"), "f(Vec([1]))")
bad("isempty-partly", AV("isempty(v) ? 1 : 2", "Int"), VEC(OWN * "Base.isempty(v::Union{Vec{Int}, Own}) = v isa Own ? true : missing"), "f(Vec([1]))")
right("isempty-partly-ok", AV("isempty(v) ? 1 : 2", "Int"), VEC(OWN * "Base.isempty(v::Union{Vec{Int}, Own}) = v isa Own ? missing : false"), "f(Vec([1]))")
bad("isempty-elem", AV("isempty(v) ? 1 : 2", "Int"), OWN * "Base.isempty(v::Vector{Own})::Int = 1", "f([Own(1)])")
bad("copy-vec", AV("copy(v)[1]", "T"), VEC("Base.copy(v::Vec{T}) where {T} = \"a\""), "f(Vec([1]))")
bad("copy-item", AV("copy(v)[1]", "T"), VEC("Base.copy(v::Vec{T}) where {T} = Any[\"a\"]"), "f(Vec([1]))")
bad("copy-array", w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), OWN * "Base.copy(v::Vector{Own})::Vector{Any} = Any[1]", "f([Own(1)])")
right("copy-vec-ok", AV("copy(v)[1]", "T"), VEC("function Base.copy(v::Vec{T})::Vec{T} where {T}\nreturn Vec{T}(copy(v.a))\nend"), "f(Vec([1]))")
bad("length-str", AS("length(v)", "Int"), STR("Base.length(s::Str)::Int128 = Int128(1)"), "f(Str(\"ab\"))")
bad("String-str", AS("String(v)", "String"), STR("Base.String(s::Str)::Symbol = :a"), "f(Str(\"ab\"))")
bad("ncodeunits-str", AS("ncodeunits(v) + 1", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end\nBase.ncodeunits(s::Str)::Float64 = 1.5", "f(Str(\"ab\"))")
bad("get-io", IOF("get(io, :compact, false) ? 1 : 2", "Int"), IOB("Base.get(io::MyIO, k::Symbol, d::Bool)::Int = 1"), "f(MyIO(IOBuffer()))")
bad("get-io-open", IOF("get(io, :compact, false) ? 1 : 2", "Int"), IOB("function Base.get(io::MyIO, k::Symbol, d::D) where {D}\nreturn nothing\nend"), "f(MyIO(IOBuffer()))")
bad("get-io-any", IOF("get(io, :compact, false) ? 1 : 2", "Int"), IOB("Base.get(io::MyIO, @nospecialize(k), @nospecialize(d)) = nothing"), "f(MyIO(IOBuffer()))")
right("get-io-default", IOF("get(io, :compact, false) ? 1 : 2", "Int"), IOB("function Base.get(io::MyIO, k::Symbol, d::D)::D where {D}\nreturn d\nend"), "f(MyIO(IOBuffer()))")
bad("haskey-io", IOF("haskey(io, :k) ? 1 : 2", "Int"), IOB("Base.haskey(io::MyIO, k::Symbol)::Missing = missing"), "f(MyIO(IOBuffer()))")
# --- through a callee: B adds no method to the declared function, but to one that Base's method of it calls
bad("copy-similar", AV("copy(v)[1]", "T"), VEC("Base.similar(v::Vec{T}) where {T} = Vector{String}(undef, length(v.a))"), "f(Vec([1]))")
bad("copy-similar4", AV("copy(v)[1]", "T"), VEC("Base.similar(v::Vec{T}, ::Type{S}, d::Dims) where {T, S} = [\"a\"]"), "f(Vec([1]))")
bad("copy-similar-pass", AV("length(copy(v))", "Int"), VEC("Base.similar(v::Vec{T}) where {T} = [\"a\"]\nBase.copyto!(a::Vector{String}, v::Vec{T}) where {T} = a"), "f(Vec([1]))")
bad("isempty-length", AV("isempty(v) ? 1 : 2", "Int"), VEC("Base.length(v::Vec{T}) where {T} = missing"), "f(Vec([1]))")
bad("size-none", AV("length(v)", "Int"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end", "f(Vec([1]))")
bad("getindex-none", AV("v[1]", "T"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)", "f(Vec([1]))")
bad("getindex-wrong", AV("v[1]", "T"), "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end\nBase.size(v::Vec{T}) where {T} = size(v.a)\nBase.getindex(v::Vec{T}, i::Int) where {T} = \"a\"", "f(Vec([1]))")
bad("getindex-one-wrong", AV("v[1]", "T"), VEC("Base.getindex(v::Vec{Int}, i::Int)::String = \"a\""), "f(Vec([1]))")
bad("iterate-wrong", "export f\nfunction f(v::P)::T where {T, P <: AbstractVector{T}}\nfor x in v\nreturn x\nend\nreturn v[1]\nend\n", VEC("Base.iterate(v::Vec{Int}, i::Int = 1) = (\"a\", 2)"), "f(Vec([1]))")
bad("str-none", AS("length(v)", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(Str(\"ab\"))")
bad("str-none-String", AS("String(v)", "String"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(Str(\"ab\"))")
bad("str-none-isempty", AS("isempty(v) ? 1 : 2", "Int"), "export Str\nstruct Str <: AbstractString; a::String; end", "f(Str(\"ab\"))")
right("str-ok", AS("length(v) + ncodeunits(v) + length(String(v))", "Int"), STR(), "f(Str(\"ab\"))")
# --- outside: a call at a container that Base declares nothing of, B's method at its own item type
bad("isempty-tuple", WS("isempty((x, 1)) ? 1 : 2", "Int"), OWN * "Base.isempty(t::Tuple{Own, Int})::Int = 1", "f(Own(1))")
bad("copy-dict", w("(d::Dict{T, Int})::Int where {T}", "length(copy(d))"), OWN * "Base.copy(d::Dict{Own, Int})::String = \"ab\"", "f(Dict(Own(1) => 1))")
bad("get-dict", w("(d::Dict{T, Int}, x::T)::Int where {T}", "get(d, x, 0)"), OWN * "Base.get(d::Dict{Own, Int}, k::Own, n::Int)::String = \"ab\"", "f(Dict(Own(1) => 1), Own(1))")
bad("haskey-dict", w("(d::Dict{T, Int}, x::T)::Int where {T}", "haskey(d, x) ? 1 : 2"), OWN * "Base.haskey(d::Dict{Own, Int}, k::Own)::Int = 1", "f(Dict(Own(1) => 1), Own(1))")
bad("length-dict", w("(d::Dict{T, Int})::Int where {T}", "length(d)"), OWN * "Base.length(d::Dict{Own, Int})::String = \"ab\"", "f(Dict(Own(1) => 1))")
bad("length-vector", w("(d::Vector{T})::Int where {T}", "length(d)"), OWN * "Base.length(d::Vector{Own})::String = \"ab\"", "f([Own(1)])")
bad("string-two", w("(x::T, y::T)::String where {T}", "string(x, y)"), OWN * "Base.string(a::Own, b::Own)::Int = 1", "f(Own(1), Own(2))")
bad("interpolate", WS("\"a \$x\"", "String"), OWN * "Base.string(a::String, b::Own)::Int = 1", "f(Own(1))")
# --- a chain: B's method of three
for (n, m_) in (("+", "x + x + x"), ("*", "x * x * x"))
    bad("chain" * n, w("(x::T)::T where {T <: FloatLike}", m_), NUM * "Base.:$n(a::My, b::My, c::My)::String = \"a\"", "f(My(1.0))")
end
right("chain-ok", w("(x::T)::T where {T <: FloatLike}", "x + x + x"), NUM * "Base.:+(a::My, b::My, c::My)::My = a", "f(My(1.0))")
bad("chain-lit", w("(x::T, y::T)::T where {T <: FloatLike}", "0.5 * x * y"), NUM * "Base.:*(a::Float64, b::My, c::My)::String = \"a\"", "f(My(1.0), My(1.0))")
# --- A's own trait, with a method of A at the trait outside the declared part; a member of B with a method of its own
XT = "export X, f, w0\n@trait X begin\nw0(x::X)::Int\nend\n"
MB = "using ..W\nexport Own\nstruct Own; raw::Int; end\n@implement X Own begin\nw0(x) = x.raw\nend\n"
XWL = ["W,L"]
for (n, mW, bW, r, mL, okL) in (
    ("isempty", "Base.isempty(x::X)::Bool = w0(x) == 0", "isempty(x) ? 1 : 2", "Int", "Base.isempty(x::Own)::Int = 1", "Base.isempty(x::Own)::Bool = true"),
    ("copy", "Base.copy(x::X)::Int = w0(x)", "copy(x)", "Int", "Base.copy(x::Own)::String = \"a\"", "Base.copy(x::Own)::Int = 2"),
    ("write", "Base.write(io::IO, x::X)::Int = write(io, UInt8(w0(x)))", "write(IOBuffer(), x)", "Int", "Base.write(io::IO, x::Own)::String = \"a\"", "Base.write(io::IO, x::Own)::Int = 1"),
    ("length", "Base.length(x::X)::Int = w0(x)", "length(x)", "Int", "Base.length(x::Own)::String = \"a\"", "Base.length(x::Own)::Int = 1"),
    ("ndims", "Base.ndims(x::X)::Int = w0(x)", "ndims(x)", "Int", "Base.ndims(x::Own)::String = \"a\"", "Base.ndims(x::Own)::Int = 1"),
    ("not", "Base.:!(x::X)::Int = w0(x)", "!x", "Int", "Base.:!(x::Own)::String = \"a\"", "Base.:!(x::Own)::Int = 1"),
    ("and", "Base.:&(x::X, y::Int)::Int = w0(x)", "x & 1", "Int", "Base.:&(x::Own, y::Int)::String = \"a\"", "Base.:&(x::Own, y::Int)::Int = 1"),
    ("get", "Base.get(x::X, i::Int, d::Int)::Int = d", "get(x, 1, 2)", "Int", "Base.get(x::Own, i::Int, d::Int)::String = \"a\"", "Base.get(x::Own, i::Int, d::Int)::Int = 1"),
    ("read", "Base.read(io::IO, ::Type{X})::Int = 1", "read(IOBuffer(\"ab\"), X)", "Int", "", ""))
    Wb = XT * mW * "\nf(x::X)::$r = $bW\n"
    isempty(mL) || m("trait-$n", XWL, u("f(Own(1))"), "W" => Wb, "L" => MB * mL)
    m("trait-$n-ok", XWL, u("f(Own(1))"), "W" => Wb, "L" => MB * okL; want = :ok)
end
# --- convert: whole for calls
right("conv-own", w("(v::Vector{T})::Nothing where {T <: Arithmetic}", "(push!(v, 1); nothing)"), NUM * "Base.convert(::Type{My}, n::Int)::My = My(Float64(n))", "f($V)")
bad("conv-own-int", w("(v::Vector{T})::Nothing where {T <: Arithmetic}", "(push!(v, 1); nothing)"), NUM * "Base.convert(::Type{My}, n::Int)::Int = n", "f($V)")
bad("conv-own-float", w("(v::Vector{T})::Nothing where {T <: FloatLike}", "(push!(v, 1.5); nothing)"), NUM * "Base.convert(::Type{My}, n::Float64)::Float64 = n", "f($V)")
bad("conv-vector", w("(::Type{T}, v::Vector{Int})::Int where {T <: Arithmetic}", "length(convert(Vector{T}, v))"), NUM * "Base.convert(::Type{Vector{My}}, v::Vector{Int})::String = \"abc\"", "f(My, [1])")
bad("conv-tuple", w("(x::T)::Tuple{T, Float64} where {T}", "(x, 1)"), OWN * "Base.convert(::Type{Tuple{Own, Float64}}, x::Tuple{Own, Int})::String = \"abc\"", "f(Own(1))")
bad("conv-up", w("(v::Vector{T})::Vector{Union{T, Missing}} where {T}", "convert(Vector{Union{T, Missing}}, v)"), OWN * "Base.convert(::Type{Vector{Union{Own, Missing}}}, v::Vector{Own})::String = \"abc\"", "f([Own(1)])")
bad("conv-union", w("(v::Vector{Union{T, Missing}}, x::T)::Int where {T}", "(v[1] = x; length(v))"), OWN * "Base.convert(::Type{Union{Own, Missing}}, v::Own)::String = \"abc\"", "f(Union{Own, Missing}[missing], Own(1))")
