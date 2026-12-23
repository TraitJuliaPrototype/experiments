# m368: the sets and members of the table's rows (definitions only)
module MD
using TraitWorld
export Gro, Nam, Sbs, GW, NV, BV, SV, AV, AM, AN, EM, LT
@trait Gro
@trait Nam
@trait Sbs
@implement Gro Sbs                              # a set and a subset
struct GW{P}; x::P; end                         # in Gro
@implement Gro GW{P} where {P}
struct NV end; @implement Nam NV                # in Nam alone
struct BV end; @implement Gro BV; @implement Nam BV   # in both
struct SV end; @implement Sbs SV                # in Sbs, so in Gro
abstract type AV end
struct AM <: AV end; @implement Gro AM          # an abstract type's member in Gro, and one outside
struct AN <: AV end
struct EM end; @implement Gro EM                # its membership ends in the rows `end…`
struct LT end                                   # joins Gro in the rows `join…`
end
