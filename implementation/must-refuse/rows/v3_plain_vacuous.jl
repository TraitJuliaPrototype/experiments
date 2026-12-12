# V3 (the review of FT-S1, P4; choice 6): in a plain module, a method that only raises at the stand-in by a fault that is
# no raise (a branch on `isbitstype(T)`) and returns outside its declaration at a real type. No fault refuses in a plain
# module, so rule 10's verdict must carry it: `check_declared` reports it, not within.
(id = "V3", way = "rule 10 in a plain module: Union{} at the stand-in by a branch fault", finding = "FT-S1 review, P4", expect = :refuse,
 package = raw"""
module MR_OwnV3
using TraitWorld
@enforce_fully_typed @trait_module
export conv4
function conv4 end
@declare conv4(::Type{T}, x)::T where {T}
end
module MR_PlainV3
import ..MR_OwnV3
struct Mine end
MR_OwnV3.conv4(::Type{T}, m::Mine) where {T} = isbitstype(T) ? 1 : error("only a bits type")
end
""",
 check = (:verdict, :MR_PlainV3))
