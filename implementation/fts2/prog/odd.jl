# A stream whose `write` returns a `UInt` (compiler §7.6): a member by use of `IO` whose result is disjoint from
# `write(io::IO, ::UInt8)::Int`; a plain build names it as a warning, a program's build refuses it.
struct OddIO <: IO end
Base.write(::OddIO, ::UInt8) = UInt(1)
struct Holder; io::IO; end
function @main(args::Vector{String})::Cint
    h = Holder(isempty(args) ? stdout : OddIO())
    n = write(h.io, 0x0a)
    return Cint(n % Int - 1)
end
