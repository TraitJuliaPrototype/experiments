module PkB
using TraitWorld
@enforce_fully_typed @trait_module
export MyIO, mk
struct MyIO <: IO; b::IOBuffer; end
Base.write(io::MyIO, x::UInt8)::Int = write(io.b, x)
Base.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt)::Int = Int(unsafe_write(io.b, p, n))
mk()::MyIO = MyIO(IOBuffer())
function Base.get(io::MyIO, k::Symbol, d::D) where {D}
return nothing
end
end
