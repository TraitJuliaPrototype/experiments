# T6 (FT-T1; traits §10.5): no false refusal. Field access and assignment at a type whose `getproperty` and
# `setproperty!` are Julia's defaults are syntax in the surface (`getfield`, `setfield!`).
(id = "T6", way = "no false refusal: field access and assignment in the surface", finding = "FT-T1", expect = :pass,
 package = raw"""
module MR_PT6
using TraitWorld
@enforce_fully_typed @trait_module surface = TraitBase
export Cell, getv, setv!
mutable struct Cell; v::Float64; end
getv(c::Cell)::Float64 = c.v
setv!(c::Cell, x::Float64)::Nothing = (c.v = x; nothing)
end
""",
 program = raw"""
module MR_ProgT6; using ..MR_PT6; main(args::Vector{String}) = (c = Cell(1.0); setv!(c, 2.0); getv(c) == 2.0 ? 0 : 1); end
""",
 check = (:fully_typed, :MR_ProgT6))
