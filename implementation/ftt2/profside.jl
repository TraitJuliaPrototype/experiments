# FT-T2 after the review (E-591): where the stage's check spends the time the heads' does not. The review's §7 asked for
# "a side-by-side profile of the heads and the stage on one node". The package check warm once, then once under the
# sampling profiler with C frames; the flat profile written to logs/, and the snapshots whose stack holds each named
# function: the review's changes (the kept-form filter, the mark's reading) and the method lookup they could lengthen.
#     julia --project=<env> profside.jl <package> <module> <label>
pkg, modname, label = ARGS[1], ARGS[2], ARGS[3]
using TraitWorld, Profile
@eval using $(Symbol(pkg))
P = getfield(@__MODULE__, Symbol(pkg))
M = Symbol(pkg) == Symbol(modname) ? P : getfield(P, Symbol(modname))
println("probe S ", label, ": ", M, "; julia ", Base.GIT_VERSION_INFO.commit_short, "; node ", gethostname(), "; load ",
        strip(read("/proc/loadavg", String)))
st = @timed TraitWorld.check_fully_typed(M; own = true)
println("warm run 1: ", round(st.time; digits = 2), " s; allocated ", round(st.bytes / 2^30; digits = 2), " GiB")
Profile.init(n = 2 * 10^7, delay = 0.005)
st = @timed @profile TraitWorld.check_fully_typed(M; own = true)
println("profiled run: ", round(st.time; digits = 2), " s; allocated ", round(st.bytes / 2^30; digits = 2), " GiB")
io = IOBuffer()
Profile.print(IOContext(io, :displaysize => (100000, 1000)); format = :flat, sortedby = :count, C = true, mincount = 5)
txt = String(take!(io))
write(joinpath(@__DIR__, "logs", "profside-" * label * ".txt"), txt)
m = match(r"Total snapshots: (\d+)", txt); total = m === nothing ? 0 : parse(Int, m[1])
println("total snapshots ", total, " (flat: the snapshots in which a frame of the function occurs)")
names = ["closed_drop_kept_bindings", "kept_same_type_binding", "binds_kept_same_type", "same_type_set", "is_kept_form",
         "operation_entry_result", "declared_operation_result", "declared_call_result", "standin_set",
         "find_method_matches", "find_simple_method_matches", "find_union_split_method_matches", "findall",
         "_methods_by_ftype", "jl_matching_methods", "ml_matches", "jl_type_intersection_env_s", "jl_subtype_env",
         "jl_type_morespecific", "abstract_call_gf_by_type", "typeinf", "_boundary!", "check_fully_typed"]
for n in names
    c = 0
    for l in split(txt, '\n')
        f = split(strip(l))
        length(f) >= 5 || continue
        any(w -> w == n || startswith(w, n * "(") || endswith(w, "." * n) || occursin("." * n * "(", w), f) || continue
        c = max(c, something(tryparse(Int, f[1]), 0))
    end
    println(rpad(n, 34), lpad(c, 8), lpad(round(100 * c / max(total, 1); digits = 1), 7), " %")
end
