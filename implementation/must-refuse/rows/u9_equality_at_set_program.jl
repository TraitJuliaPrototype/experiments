# U9 (the review of FT-T1; open issue 282 (c)): `Equatable`'s kept forms have methods of `==`, `isequal` and `hash`, and
# Julia's lookup at a value known by a set reports those calls ambiguous (the review's probe C), as it did for `convert`'s
# forwarders. A `pass` row: a program that compares and hashes values known by a set is fully typed.
(id = "U9", way = "no false refusal: isequal and hash at values known by a set, in a program", finding = "FT-T1 review (open issue 282 (c))", expect = :pass,
 package = raw"""
module MR_PU9
using TraitWorld
@enforce_fully_typed @trait_module
export ShpU9, arU9, CirU9, SqU9, samekey
@trait ShpU9 begin
    arU9(s::ShpU9)::Float64
end
struct CirU9; r::Float64; end
struct SqU9; a::Float64; end
@implement ShpU9 CirU9 begin
    arU9(c) = c.r
end
@implement ShpU9 SqU9 begin
    arU9(c) = c.a
end
samekey(x::ShpU9, y::ShpU9)::Bool = isequal(x, y) && hash(x) == hash(y)
end
""",
 program = raw"""
module MR_ProgU9; using ..MR_PU9
const SH = ShpU9[CirU9(1.0), SqU9(1.0)]
main(args::Vector{String}) = samekey(SH[1], SH[1 + (length(args) % 2)]) ? 0 : 1
end
""",
 check = (:fully_typed, :MR_ProgU9))
