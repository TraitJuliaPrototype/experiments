# fc1-review (E-613, the addendum), kept for C-192 (E-614, gate n118): a member by use of `IO` whose `write` has two returns, "one" (outside
# `write(io::IO, ::UInt8)::Int`) and an `Int`. The build inlines the body; the phi joining its returns is typed by the
# call's declared result, so the build neither asserts nor refuses the branch. With one argument the byte is 0x01.
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
function @main(args::Vector{String})::Cint
    h = Holder(isempty(args) ? stdout : S(41))
    n = write(h.io, UInt8(length(args)))
    println(Core.stdout, "write returned ", n, " (", typeof(n), ")")
    return Cint(0)
end
