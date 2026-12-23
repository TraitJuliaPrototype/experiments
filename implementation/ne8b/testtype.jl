# ne8b (E-774): finding 420, a negative type test about an open set at an open value. The entry passes, and a run raises.
using TraitWorld
module RTy
using TraitWorld
@warn_not_fully_typed @trait_module
export e, Wr
struct Wr{T}; x::T; end
function e(x::Wr{T})::Int where {T <: Base.Equatable}
    return x isa Base.Equatable ? "s" : 1
end
end
r = check_bounds(RTy; ms = collect(methods(RTy.e))); println("the check of e: ", [v.verdict for v in r.verdicts])
println("e(Wr(1)) = ", RTy.e(RTy.Wr(1)))
Base.:(==)(a::RTy.Wr{Int}, b::RTy.Wr{Int})::Bool = a.x == b.x
Base.hash(a::RTy.Wr{Int}, h::UInt)::UInt = hash(a.x, h)
@implement Base.Equatable RTy.Wr{Int}
r = check_bounds(RTy; ms = collect(methods(RTy.e))); println("with Wr{Int} a member, the check of e: ", [v.verdict for v in r.verdicts])
println("e(Wr(1)): ", try RTy.e(RTy.Wr(1)) catch err; sprint(showerror, err) end)
