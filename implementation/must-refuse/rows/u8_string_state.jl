# U8 (the review of FT-T1, H3; traits §10.1, §10.6): BaseTraits declares every `AbstractString` a member of
# `Reiterable{Char}`. The state is no parameter of the trait: `iterstate` is per member, checked at the member's check.
# A package's string type whose `iterate` state is a `UInt` is a member by the family, with no state promised for it,
# and iterates through a box of `Iterable{Char}`. A `pass` row: the type is a member and its items come through the box.
(id = "U8", way = "a package's AbstractString whose iterate state is not an Int", finding = "FT-T1 review", expect = :pass,
 package = raw"""
module MR_PU8
export StrU8
struct StrU8 <: AbstractString; s::String; end
Base.ncodeunits(x::StrU8) = ncodeunits(x.s)
Base.codeunit(x::StrU8) = UInt8
Base.codeunit(x::StrU8, i::Integer) = codeunit(x.s, i)
Base.isvalid(x::StrU8, i::Integer) = isvalid(x.s, i)
Base.iterate(x::StrU8) = iterate(x, UInt(1))
function Base.iterate(x::StrU8, i::UInt)
    r = iterate(x.s, Int(i))
    r === nothing && return nothing
    return (r[1], UInt(r[2]))
end
end
""",
 check = (:holds, "MR_PU8.StrU8(\"ab\") isa TraitWorld.Reiterable{Char} && (cs = Char[]; for c in TraitWorld.Dynamic{TraitWorld.Iterable{Char}}(MR_PU8.StrU8(\"ab\")); push!(cs, c); end; cs == ['a', 'b'])"))
