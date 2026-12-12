# A stream whose `write` the build cannot type (compiler §7.6): a member by use of `IO` whose result the build cannot show
# within `write(io::IO, ::UInt8)::Int` (it is `Any`, a value through an inference barrier); the build asserts it where it
# returns and names it.
struct Wide <: IO end
Base.write(::Wide, b::UInt8) = Base.inferencebarrier(1)
struct Holder; io::IO; end
function @main(args::Vector{String})::Cint
    h = Holder(isempty(args) ? stdout : Wide())
    n = write(h.io, 0x0a)
    return Cint(n % Int - 1)
end
