# The review of stage c192 (r3): a nested split in a closed build. `write(::Outer, ::UInt8)` calls `write(::IO, ::UInt8)`
# at its field typed `IO` on one path, and returns "three" on the other; `write(::Inner, ::UInt8)` returns "one" or 1.
# Both are wider than `write(io::IO, ::UInt8)::Int`. With no argument the program writes to stdout; with one, the byte
# 0x01 goes through Outer to Inner, which returns "one"; with two, Outer returns "three".
struct Inner <: IO; end
Base.write(::Inner, b::UInt8) = b == 0x01 ? "one" : 1
struct Outer <: IO; io::IO; end
Base.write(o::Outer, b::UInt8) = b == 0x01 ? write(o.io, b) : "three"
struct Holder; io::IO; end
function @main(args::Vector{String})::Cint
    h = Holder(isempty(args) ? stdout : Outer(Inner()))
    n = write(h.io, UInt8(length(args)))
    println(Core.stdout, "write returned ", n, " (", typeof(n), ")")
    return Cint(0)
end
