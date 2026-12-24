module PkB
export MyIO, mk
struct MyIO <: IO; b::IOBuffer; end
Base.write(io::MyIO, x::UInt8) = write(io.b, x)
Base.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt) = Int(unsafe_write(io.b, p, n))
mk() = MyIO(IOBuffer())
Base.get(io::MyIO, k::Symbol, d) = nothing
end
