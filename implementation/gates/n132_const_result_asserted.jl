# Gate (compiler §7.1; traits §7.7, §7.9; open issue 316): an operation's call at a box is asserted to its declared
# result, never joined with the member's own result that constant propagation reaches. A box made by `new` alone (Core's
# `_new_dynamic`, which no constructor and so no member check precedes) at `FW{Int64}`, whose `gsz` returns a `Float64`
# where `Int` is declared: the call's inferred type is the declared `Int64`, and the call raises (the assertion's
# `TypeError`) where on `next` it returned `1.5`, typed `Union{Float64, Int64}`. The control: the same at `GW{Int64}`,
# whose check passes, returns `2` and its code is `return 2`.
#     julia --project=<TraitWorld> n132_const_result_asserted.jl
# project: TraitWorld
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
rawbox(n) = gsz(Core._new_dynamic(Dynamic{Grow}, FW(n)))
rawgood(n) = gsz(Core._new_dynamic(Dynamic{Grow}, GW(n)))
fails = String[]
rt = Base.return_types(rawbox, (Int,))[1]
r = try repr(rawbox(3)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 120) end
println("rawbox: inferred ", rt, "; rawbox(3): ", r)
rt <: Int || push!(fails, "rawbox's call is typed $rt, not within the declared Int")
startswith(r, "raised") || push!(fails, "rawbox(3) returned $r, outside the declared Int")
rg = Base.return_types(rawgood, (Int,))[1]
g = try repr(rawgood(3)) catch e; "raised " * first(sprint(showerror, e), 120) end
ct = replace(string(code_typed(rawgood, (Int,))[1]), '\n' => ' ', r"\s+" => ' ')
println("rawgood: inferred ", rg, "; rawgood(3): ", g, "; ", first(ct, 200))
g == "2" || push!(fails, "the control rawgood(3) gives $g, not 2")
occursin(r"CodeInfo\( 1 ─ return 2 \)", ct) || push!(fails, "the control's code is not `return 2`")
isempty(fails) || error("n132_const_result_asserted: " * join(fails, "; "))
println("n132_const_result_asserted: OK")
