# why.jl: what Julia-side rule 10 says of a partly overlapping method of get at an IO (iopart-nothing)
using TraitWorld; const TW = TraitWorld
module L
using TraitWorld
@enforce_fully_typed @trait_module
export MyIO
struct MyIO <: IO; b::IOBuffer; end
Base.write(io::MyIO, x::UInt8)::Int = write(io.b, x)
Base.unsafe_write(io::MyIO, p::Ptr{UInt8}, n::UInt)::Int = Int(unsafe_write(io.b, p, n))
function Base.get(io::MyIO, k::Symbol, d::D) where {D}
return nothing
end
end
m = which(get, Tuple{L.MyIO, Symbol, Bool}); println(m)
es = TW._entries_at(typeof(get)); foreach(println, es)
for v in Base.invokelatest(TW._declared_verdicts, m, es); println(v.kind, "  sig ", v.sig, "  rt ", v.rt, "  declared ", v.declared); end
println(TW.check_declared(L))
