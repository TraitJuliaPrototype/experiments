# The review of stage c192, probe r4: the codes the build's check of a program makes (`closed_check`), listed, so two
# builds' (or two runs') checks can be compared code by code. The phi scan's counts differ between julia next 9f91f7c2b1
# and the fix 6e824067fa on the ODE program only (9,614 and 9,588 codes): is that the fix, or the check's order?
#     julia --project=<env> r4_codes.jl <out file> <app.jl> [args…]
# Writes one line per code: the instance, and the types of its φs in order.
const CC = Base.Compiler
out, app = ARGS[1], abspath(ARGS[2])
rest = ARGS[3:end]
empty!(ARGS); append!(ARGS, rest)
Base.include(Main, app)
rc = try Base.invokelatest(getglobal(Main, :main), String[rest...]) catch e; println("raised: ", first(sprint(showerror, e), 200)); -1 end
println("# r4: julia ", Base.GIT_VERSION_INFO.commit_short, " ", basename(app), " main returned ", rc)
f = getglobal(Main, :main)
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
world = Base.get_world_counter()
keep = CC.ClosedCheck(nothing)
t0 = time()
errors, _ = CC.closed_check(Any[mi], world, nothing; keep)
lines = String[]
for ci in keep.codes
    src = ci.inferred
    src isa Core.CodeInfo || continue
    phis = String[string(CC.widenconst(src.ssavaluetypes[i])) for (i, st) in enumerate(src.code) if st isa Core.PhiNode]
    push!(lines, string(CC.get_ci_mi(ci), " | ", length(src.code), " stmts | φ ", join(phis, "; ")))
end
CC.closed_drop!(keep, world)
sort!(lines)
open(out, "w") do io
    foreach(l -> println(io, l), lines)
end
println("check: ", round(time() - t0, digits = 1), " s, ", length(lines), " codes, ", length(unique(lines)), " distinct, ",
        length(errors), " faults listed; written to ", out)
exit(0)
