# W-176: what the loaded images hold for the instances a session compiled. After `using` the packages named in
# ARGS[2:end], each signature of the compile trace ARGS[1] is looked up and classed:
#   - "absent": no instance, or an instance with no code valid in this world;
#   - "inferred only": a CodeInstance valid now with inferred code and no machine code (PE-32's pattern);
#   - "machine code": a CodeInstance valid now with machine code (compiled again under another policy or owner).
# A signature that names a type made in the session (Main's closures) does not evaluate: "session type".
# Usage: julia --project=<env> image_reach.jl <trace> Pkg1 Pkg2 ...    A report: it asserts nothing.
for p in ARGS[2:end]
    Core.eval(Main, :(using $(Symbol(p))))
end
for (_, m) in Base.loaded_modules           # every loaded module's name, so the trace's qualified names evaluate
    isdefined(Main, nameof(m)) || Core.eval(Main, :(const $(nameof(m)) = $m))
end
const W = Base.get_world_counter()
classes = Dict{String,Vector{Tuple{Float64,String}}}()
for l in readlines(ARGS[1])
    m = match(r"^#=\s*([0-9.]+) ms =# precompile\((.*?)\)(\s*#.*)?$", l)
    m === nothing && continue
    ms = parse(Float64, m.captures[1]); sig = m.captures[2]
    tt = try Core.eval(Main, Meta.parse(sig)) catch; nothing end
    cls = if !(tt isa Type && tt <: Tuple)
        "session type"
    else
        u = Base.unwrap_unionall(tt)
        f = u.parameters[1]
        mi = try
            Base.method_instance(isdefined(f, :instance) ? f.instance : f, Tuple{u.parameters[2:end]...})
        catch
            nothing
        end
        if !(mi isa Core.MethodInstance) || !isdefined(mi, :cache)
            "absent"
        else
            c = "absent"; ci = mi.cache
            while true
                if ci.min_world <= W <= ci.max_world
                    if ci.invoke != C_NULL
                        c = "machine code (owner $(ci.owner === nothing ? "plain" : string(ci.owner)))"; break
                    elseif isdefined(ci, :inferred) && ci.inferred !== nothing
                        c = "inferred only"
                    end
                end
                isdefined(ci, :next) || break
                ci = ci.next
            end
            c
        end
    end
    push!(get!(classes, cls, Tuple{Float64,String}[]), (ms, sig))
end
println("trace: ", ARGS[1], "; loaded: ", join(ARGS[2:end], " "))
for (cls, v) in sort(collect(classes), by = x -> -sum(first, x[2]))
    sort!(v; rev = true)
    println(rpad(cls, 40), lpad(length(v), 4), " instances ", lpad(round(sum(first, v); digits = 1), 7), " ms")
    for (ms, s) in first(v, 12)
        println("    ", lpad(ms, 6), " ms  ", first(s, 150))
    end
end
