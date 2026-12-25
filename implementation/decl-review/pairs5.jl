# decl-review: partly overlapping methods of functions that the base declared too; members by a trait; a named set; promotions by constructors
include(joinpath(@__DIR__, "pairs3.jl")); empty!(PS)
OWN = "export Own\nstruct Own; raw::Int; end\n"
IOW(m_) = "export MyIO\nstruct MyIO <: IO; b::IOBuffer; end\n$m_\n"
UW = "Base.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt)::Int = Int(unsafe_write(io.b, p, n))"
FW = "export f\nfunction f(io::IO)::Int\nreturn write(io, 0x01) + 1\nend\n"
FH = "export f\nfunction f(x::T)::UInt where {T}\nreturn hash(x) + hash(x, UInt(1))\nend\n"
# an argument left untyped, as ordinary code writes it: right and wrong
p("hash-open-ok", FH, OWN * "Base.hash(x::Own, h) = hash(x.raw, h)", u("f(Own(1))"); want = :ok)
p("hash-open", FH, OWN * "Base.hash(x::Own, h) = 1", u("f(Own(1))"))
p("hash-integer", FH, OWN * "Base.hash(x::Own, h::Integer)::Int = 1", u("f(Own(1))"))
p("write-open-ok", FW, IOW("Base.write(io::MyIO, x::Union{UInt8, Int8})::Int = write(io.b, x)\n" * UW), u("f(MyIO(IOBuffer()))"); want = :ok)
p("write-open", FW, IOW("Base.write(io::MyIO, x::Union{UInt8, Int8})::Nothing = nothing\n" * UW), u("f(MyIO(IOBuffer()))"))
p("write-any", FW, IOW("Base.write(io::MyIO, @nospecialize(x)) = nothing\n" * UW), u("f(MyIO(IOBuffer()))"))
p("read-open", "export f\nfunction f(io::IO)::Int\nreturn Int(read(io, UInt8))\nend\n", IOW("Base.read(io::MyIO, t::Union{Type{UInt8}, Type{Int8}})::String = \"a\""), u("f(MyIO(IOBuffer()))"))
p("uwrite-open", "export f\nfunction f(io::IO)::Nothing\nprint(io, \"ab\")\nreturn nothing\nend\n", IOW("Base.write(io::MyIO, x::UInt8)::Int = 1\nBase.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::Integer)::String = \"a\""), u("f(MyIO(IOBuffer()))"))
p("eq-partly", "export f\nfunction f(x::T, y::T)::Int where {T <: Base.Equatable}\nreturn x == y ? 1 : 2\nend\n", OWN * "Base.:(==)(a::Own, b)::Bool = false\n@implement Base.Equatable Own", u("f(Own(1), Own(1))"); want = :ok)
p("show-partly", "export f\nfunction f(io::IO, x::T)::Nothing where {T}\nreturn show(io, x)\nend\n", OWN * "Base.show(io, x::Own) = 1", u("f(IOBuffer(), Own(1))"))
# a type that says it is an array and has no size or getindex, met through the library's trait
NO = "export Vec\nstruct Vec{T} <: AbstractVector{T}; a::Vector{T}; end"
p("trait-none-length", "export f\nfunction f(v::Indexable{T})::Int where {T}\nreturn length(v)\nend\n", NO, u("f(Vec([1]))"))
p("trait-none-getindex", "export f\nfunction f(v::Indexable{T})::T where {T}\nreturn v[1]\nend\n", NO * "\nBase.size(v::Vec{T}) where {T} = size(v.a)", u("f(Vec([1]))"))
# promotions by constructors, beside a Float64 and beside an Int
CV = "Du{Float64}(x::Du{Float32}) = Du{Float64}(Float64(x.v), Float64(x.d))"
R32c = RI * "Base.promote_rule(::Type{Du{Float64}}, ::Type{Float64}) = Du{Float64}\nBase.promote_rule(::Type{Du{Float32}}, ::Type{Float64}) = Du{Float64}\n" * CV
RI2c = "Base.promote_rule(::Type{Du{Float64}}, ::Type{Int}) = Du{Float64}\nBase.promote_rule(::Type{Du{Float32}}, ::Type{Int}) = Du{Float64}\n" * CV
RI3c = "Base.promote_rule(::Type{Du{Float64}}, ::Type{Int}) = Du{Float64}\n"
p("wide32c-lt", FL("x < 0.5 ? x : x"), FAM(R32c), u("f($D32)")); p("wide32c-half", FL("0.5 * x"), FAM(R32c), u("f($D32)"))
p("wide32c-int", FL("2 * x"), FAM(RI2c), u("f($D32)")); p("wide32c-int-lt", FL("x < 2 ? x : x"), FAM(RI2c), u("f($D32)"))
p("same32c-int-lt", FL("x < 2 ? x : x"), FAM(RI3c), u("f($D32)"))
# a set named by a package under both
NS = "@trait MachineFloat <: All{FloatLike, Floatable}\n@implement MachineFloat Float64\n@implement MachineFloat Float32\n"
for (n, b, r) in (("add", "x + x", "T"), ("half", "0.5 * x", "T"), ("f64", "Float64(x + x)", "Float64"))
    p("named-$n", "export f, MachineFloat\n" * NS * "function f(x::T)::$r where {T <: MachineFloat}\nreturn $b\nend\n", OWN, u("f(1.0f0)"); want = :ok)
end
# a type assertion on a value that is one of two types
p("assert-union", "export f\nfunction f(x::Union{T, Float64})::Float64 where {T <: FloatLike}\nreturn x::Float64\nend\n", OWN, u("f(big(1.0))"))
