# ends.jl <program.jl> <packages,…> [regex] [module to log, default 4] : what ends the check's own compiled code when a module of a script ends.
# The program's modules are evaluated one after another in a session; at one of them Julia's log of ended code is on. Each logged ending of an instance whose
# signature matches the pattern is printed with its chain and its cause; per module the time, the compile time and what was compiled again.
#     julia --project=<env> ends.jl wt/pkb-p/main/prog16.jl TraitWorld,FTP16
for p in split(ARGS[2], ','); @eval using $(Symbol(p)); end
const PAT = Regex(get(ARGS, 3, "_package_check_at_end|_definition_hook|_member_hook|_walk")); const AT = parse(Int, get(ARGS, 4, "4"))
Base.cumulative_compile_timing(true)
src = read(ARGS[1], String); src = src[1:findfirst("function (@main)", src)[1]-1]
parts = split(src, r"(?=\n# the (program's block|plain twin))")
const DONE = Any[]
for (k, p) in enumerate(parts)
    log = k == AT + 1 ? ccall(:jl_debug_method_invalidation, Any, (Cint,), 1) : nothing
    t = time(); c = Base.cumulative_compile_time_ns()[1]
    Core.println("# part ", k - 1); include_string(Main, String(p))
    println("module ", k - 1, ": ", round(time() - t; digits = 2), " s, compile ", round((Base.cumulative_compile_time_ns()[1] - c) / 1e9; digits = 2), " s")
    if log !== nothing
        ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); append!(DONE, log)
    end
    k - 1 == AT + 2 && break
end
short(x) = first(replace(string(x isa Core.MethodInstance ? x.specTypes : x), "TraitWorld." => ""), 230)
function report(log)
    stack = Any[]; hits = Any[]; i = 1; n = 0; causes = Dict{String,Vector{Int}}(); since = 0
    while i <= length(log)
        x = log[i]
        if x isa Core.MethodInstance && i < length(log) && log[i+1] isa Int32
            d = Int(log[i+1]); n += 1; since += 1
            length(stack) > d && resize!(stack, d); while length(stack) < d; push!(stack, nothing); end; push!(stack, x)
            occursin(PAT, string(x.specTypes)) && push!(hits, copy(stack))
            i += 2
        elseif x isa String
            c = string(x, " <- ", short(log[i-1])); v = get!(causes, c, [0, 0]); v[1] += 1; v[2] += since; since = 0
            for h in hits
                println("== ended by ", c); for (j, m) in enumerate(h); m === nothing || println("   ", j - 1, " ", short(m)); end
            end
            empty!(hits); empty!(stack); i += 1
        else; i += 1; end
    end
    # (ended with no cause named: by `jl_invalidate_code_instance`, a caller in Julia, as `closed_end_code!`)
    for h in hits; println("== ended with no cause named"); for (j, m) in enumerate(h); m === nothing || println("   ", j - 1, " ", short(m)); end; end
    println("ended with no cause named: ", since)
    println("instances ended: ", n, "; the causes (times, instances):")
    for (c, v) in sort!(collect(causes); by = x -> -x[2][2])[1:min(end, 25)]; println("  ", v, " ", c); end
end
report(DONE)
