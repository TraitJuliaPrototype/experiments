# E-564 (b): inside the library's check instances at a load: for each main-thread sample under a check-instance frame,
# the library function nearest the leaf, and what runs under it (compiling: inference or code generation; or the work).
# Usage: julia --project=<env> check_profile.jl Pkg1 Pkg2 ...
using Profile
const LIB = ["_check_at_load!", "_ensure_check_instances!", "_check_instance", "_judge_check_endings!",
             "_take_loaded_check_instances!", "_valid_check_instance", "_sync_image_records!", "_make_check_ci",
             "_find_check_ci", "_anchor_mi", "_records_from_entry!", "_records_at", "_record_checks!", "_restore_checked!",
             "_sync_image_checks!", "_record_forwarders!", "_forget_records!", "_declared_result", "_kept_check_result"]
const COMPILE = ["typeinf", "jl_type_infer", "jl_compile_method_internal", "jl_compile_codeinst", "jl_emit_codeinst", "jl_generate_fptr", "jl_add_to_ee"]
Profile.init(n = 10^7, delay = 0.0005)
for p in ARGS
    Profile.clear()
    t = @elapsed @profile Core.eval(Main, :(using $(Symbol(p))))
    data, lidict = Profile.retrieve()
    by = Dict{String,Int}(); total = 0; inlib = 0
    start = 1; n = length(data); i = 3
    while i <= n
        if data[i] == 0 && data[i-1] == 0 && data[i-2] in 1:3
            tid = data[i-5]; sleeping = data[i-2] != 1; frames = @view data[start:i-6]; start = i + 1
            if tid == 1 && !sleeping && !isempty(frames)
                total += 1
                names = String[]   # leaf first
                for ip in frames, fr in get(lidict, ip, Base.StackTraces.StackFrame[]); push!(names, string(fr.func)); end
                k = findfirst(nm -> nm in LIB, names)
                if k !== nothing
                    inlib += 1
                    comp = any(nm -> any(c -> occursin(c, nm), COMPILE), names[1:k-1])
                    leaf = k > 1 ? names[1] : "(itself)"
                    j = findfirst(nm -> any(c -> occursin(c, nm), COMPILE), names[1:k-1])
                    callee = j === nothing ? "" : string(" via ", names[min(k - 1, j + 1):k-1][end])
                    key = string(names[k], comp ? " | compiling" * callee : " | work: " * leaf)
                    by[key] = get(by, key, 0) + 1
                    if comp && by[key] == 40 && get(ENV, "STACK", "0") == "1"
                        println("  a stack (leaf first) of ", key, ":")
                        for nm in names[1:min(end, k + 2)]; println("      ", nm); end
                    end
                end
            end
            i += 3; continue
        end
        i += 1
    end
    println("P ", p, " ", round(t, digits = 3), " s, ", total, " samples, ", inlib, " under the check instances")
    for (k, v) in sort(collect(by), by = x -> -x[2])[1:min(end, 14)]
        println("    ", lpad(v, 5), "  ", k)
    end
end
