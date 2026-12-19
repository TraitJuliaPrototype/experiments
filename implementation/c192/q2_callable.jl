# C-192 q2 (E-614): a function known only as `Callable{Tuple{Float64}, Float64}` whose body has two returns, 1 (outside
# `Float64`) and 2.0. (a) a session: the call is the dynamic call and the box's check (compiler §7.4), never a split;
# (b) the build's check in a session (`closed_check`): the call branches over the signature's members (§7.6), the
# closure's body inlined, and must keep the box's check (`Core._callable_result`). Each: the code's φs and checks, the
# phi scan, and for (a) the verdict.
#     julia --project=<TraitWorld> q2_callable.jl
using TraitWorld
include(joinpath(@__DIR__, "scan", "phiscan.jl"))
const CC = Base.Compiler
println("# q2: julia ", Base.GIT_VERSION_INFO.commit_short)
const CF = Callable{Tuple{Float64}, Float64}
call1(v::Vector{CF}, x::Float64) = v[1](x)
module PCall
const CF = Core.Callable{Tuple{Float64}, Float64}
main(args::Vector{String}) = (v = CF[x -> x > 0 ? 1 : 2.0]; v[1](Float64(length(args))))
end
showlines(src) = for (i, st) in enumerate(src.code)
    s = string(st)
    (st isa Core.PhiNode || occursin("_callable_result", s) || occursin("typeassert", s) || occursin("isa", s) ||
     occursin("return", s)) && println("    ", i, ": ", first(s, 160), " :: ", src.ssavaluetypes[i])
end
println("(a) a session")
v = CF[x -> x > 0 ? 1 : 2.0]
src, rt = only(Base.code_typed(call1, (Vector{CF}, Float64)))
println("  code of call1 (", rt, "):"); showlines(src)
println("  phi sites: ", length(PhiScan.scan_code(src)))
r = try Base.invokelatest(call1, v, 1.0) catch e; e end
println("  call1(v, 1.0): ", r isa TypeError ? "checked" : r isa Exception ? "error" : r isa Float64 ? "within" : "HOLE",
        " (", r isa Exception ? first(sprint(showerror, r), 120) : repr(r), ")")
println("  plain Julia's answer (the closure called as itself): ", repr(Base.invokelatest(v[1], 1.0)))
println("(b) the build's check of PCall.main")
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(PCall.main), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
println("  faults the check lists: ", length(errors), " ", [typeof(e[2]) for e in errors])
for ci in keep.codes
    m = CC.get_ci_mi(ci)
    (m.def isa Method && m.def.name === :main && parentmodule(m.def) === PCall) || continue
    s = ci.inferred
    s isa Core.CodeInfo || continue
    println("  the check's code of main:"); showlines(s)
    println("  phi sites: ", PhiScan.scan_code(s))
end
CC.closed_drop!(keep, world)
println("q2: done")
