# U1 (the review of FT-T1; traits §10.6, §7.8; T-198): `ConvertsTo{T}` has no kept forms, so a box that holds a member
# does not convert. A method at an intersection with a trait that erases by default (`@default_dynamic`) is defined at
# the intersection's kept forms, and its forwarder boxes a plain member there (traits §7.8): inside the method the
# argument is a box, and `convert(Float64, s)` has no method at it. The package check reads the variable at its box by
# the operation's declared result (row T7), so it passes. The row asks the call to run: it passes where the package is
# refused or the program's call returns.
(id = "U1", way = "ConvertsTo{T} in an intersection with an erasing trait: the forwarder's box has no conversion", finding = "FT-T1 review, H1", expect = :refuse,
 package = raw"""
module MR_PU1
using TraitWorld
@enforce_fully_typed @trait_module
export ShpU1, arU1, scaledU1
@trait ShpU1 begin
    @default_dynamic
    arU1(s::ShpU1)::Float64
end
scaledU1(s::All{ShpU1, ConvertsTo{Float64}})::Float64 = arU1(s) + convert(Float64, s)
end
""",
 program = raw"""
module MR_ProgU1
using TraitWorld, ..MR_PU1
struct SqU1; a::Float64; end
@implement ShpU1 SqU1 begin
    arU1(s) = s.a * s.a
end
Base.convert(::Type{Float64}, s::SqU1) = s.a
@implement ConvertsTo{Float64} SqU1
main(args::Vector{String}) = scaledU1(SqU1(2.0)) == 6.0 ? 0 : 1
end
""",
 check = (:holds, "MR_ProgU1.main(String[]) == 0"))
