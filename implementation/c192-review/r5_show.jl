# The review of stage c192, probe r5 (r4 with the code printed): the build check of a program, and the optimized code of
# each code whose instance matches a pattern (ENV R5_PATTERN), as the check made it.
#     R5_PATTERN=<text> julia --project=<env> r5_show.jl <out file> <app.jl> [args…]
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
pat = get(ENV, "R5_PATTERN", "_sync_out!")
lines = String[]
for ci in keep.codes
    src = ci.inferred
    src isa Core.CodeInfo || continue
    m = CC.get_ci_mi(ci)
    occursin(pat, string(m)) || continue
    push!(lines, sprint() do io
        println(io, "== ", m, " (", length(src.code), " statements)")
        for (i, st) in enumerate(src.code)
            println(io, "  ", i, ": ", first(replace(string(st), r"\s+" => " "), 230), " :: ", src.ssavaluetypes[i])
        end
    end)
end
CC.closed_drop!(keep, world)
sort!(unique!(lines))
open(out, "w") do io
    foreach(l -> print(io, l), lines)
end
println("check: ", round(time() - t0, digits = 1), " s, ", length(lines), " distinct codes matching ", pat, "; written to ", out)
exit(0)
