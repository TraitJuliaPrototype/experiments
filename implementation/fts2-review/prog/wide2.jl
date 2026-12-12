# As ../../fts2/prog/wide.jl, but the stream's `write` returns a `UInt` through the barrier: the build asserts the member
# (wider), and the binary raises `TypeError` where a session returns the value (compiler §7.6).
struct Wide2 <: IO end
Base.write(::Wide2, b::UInt8) = Base.inferencebarrier(UInt(1))
struct Holder2; io::IO; end
function @main(args::Vector{String})::Cint
    h = Holder2(isempty(args) ? stdout : Wide2())
    n = write(h.io, 0x0a)
    println(Core.stdout, "n = ", n, " :: ", typeof(n))
    return Cint(0)
end
