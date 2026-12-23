# ne9 (E-801): runs of the five entries of the cores that pass since this stage, at several instances each; the audit in README.md
# says why every other run is right. An integrator is made uninitialized: the entries read none of its fields.
#     julia --project=../ne8/env audit.jl <TableCore.jl>
include(ARGS[1])
using ODECore, TraitWorld
const T = TableCore
raised(f) = try f(); "returns" catch e; string("raises ", nameof(typeof(e))) end
struct Rev; n::Int; end
Base.eltype(::Type{Rev}) = Int
# (a column of a program's own)
T.@implement T.Column{Int} Rev begin
    nrows(c) = c.n
    cell(c, i) = c.n - i
end
t = T.emptytable()
println("nrow, no column: ", T.nrow(t))
for (n, c, w) in Any[("a", [1, 2], "returns"), ("b", ["x", "y"], "returns"), ("c", Union{Missing,Int}[1, missing], "returns"), ("d", Any[1, "x"], "returns"),
        ("e", Rev(2), "returns"), ("a", [1, 2], "raises ArgumentError"), ("f", [1], "raises DimensionMismatch")]
    r = raised(() -> T.addcolumn!(t, n, c))
    println(r == w ? "ok   " : "NOT  ", "addcolumn! ", n, " ", typeof(c), ": ", r, "; nrow ", T.nrow(t), ", ncol ", T.ncol(t))
end
raw(S) = ccall(:jl_new_struct_uninit, Any, (Any,), S)
for S in Any[ODECore.ParamIntegrator{Vector{Float64},Float64,Nothing}, ODECore.ParamIntegrator{Vector{BigFloat},BigFloat,Vector{Int}}, ODECore.ParamIntegrator{Any,Any,Any}]
    i = raw(S); println(ODECore.terminate!(i) === nothing && getfield(i, :terminated) === true ? "ok   " : "NOT  ", "terminate! ", S)
end
for S in Any[ODECore.Tsit5Integrator{Float64,Nothing}, ODECore.Tsit5Integrator{Float32,Int}, ODECore.Tsit5Integrator{BigFloat,Any}], (f, n) in ((ODECore.step_terminate!, :terminated), (ODECore.step_dt_reset!, :dt_reset))
    i = raw(S); println(f(i) === nothing && getfield(i, n) === true ? "ok   " : "NOT  ", f, " ", S)
end
