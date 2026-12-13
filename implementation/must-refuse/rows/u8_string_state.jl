# U8 (the review of FT-T1; traits §10.1, §10.6, §10.4's rule on open abstract types): BaseTraits declares every
# `AbstractString` a member of `Reiterable{Char, Int}`. A package's string type whose `iterate` state is not an `Int`
# (here a `UInt`) is a member by that family, and its membership's check fails (`check_member`, `check_laws`). Traits
# §11.1: a member whose check fails raises `ImplementError` at its first use. The row passes where the type is no member
# or its use through the trait raises `ImplementError`.
(id = "U8", way = "a package's AbstractString whose iterate state is not an Int", finding = "FT-T1 review", expect = :refuse,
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
 check = (:holds, "try !(MR_PU8.StrU8(\"ab\") isa TraitWorld.Iterable{Char}) || (for _ in TraitWorld.Dynamic{TraitWorld.Iterable{Char, Int}}(MR_PU8.StrU8(\"ab\")); end; false) catch e; e isa TraitWorld.ImplementError end"))
