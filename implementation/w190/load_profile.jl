# GT-2: a sampling profile of `using TraitTables, TraitCSV` (the runtime's sampler, as e548/profile.jl). Each sample is
# attributed to the outermost TraitWorld frame on its stack (the library's entry the work runs under), and to the
# innermost TraitWorld frame; samples with no TraitWorld frame count as "not the library".
# Usage: julia --project=<env> load_profile.jl <out-prefix>      E548_DELAY_US (default 250)
const OUT = ARGS[1]
delay_ns = UInt64(parse(Int, get(ENV, "E548_DELAY_US", "250")) * 1000)
ccall(:jl_profile_init, Cint, (Csize_t, UInt64), 20_000_000, delay_ns) == 0 || error("jl_profile_init")
ccall(:jl_profile_clear_data, Cvoid, ())
t0 = time_ns()
ccall(:jl_profile_start_timer, Cint, (UInt8,), 0) >= 0 || error("jl_profile_start_timer")
@eval using TraitTables, TraitCSV
ccall(:jl_profile_stop_timer, Cvoid, ())
wall = (time_ns() - t0) / 1e6
len = ccall(:jl_profile_len_data, Csize_t, ())
data = copy(unsafe_wrap(Array, ccall(:jl_profile_get_data, Ptr{UInt}, ()), (Int(len),)))
samples = Vector{Vector{UInt}}()
let start = 1, i = 1
    while i <= length(data)
        if i >= 6 && data[i] == 0 && data[i-1] == 0 && data[i-2] in 1:3
            push!(samples, data[start:i-6]); start = i + 1
        end
        i += 1
    end
end
const frames_of = Dict{UInt,Vector{Base.StackTraces.StackFrame}}()
lookup(ip) = get!(() -> Base.StackTraces.lookup(Ptr{Cvoid}(ip)), frames_of, ip)
function modof(fr)
    li = fr.linfo
    li isa Core.CodeInstance && (li = li.def)
    li isa Core.ABIOverride && (li = li.def)
    li isa Core.MethodInstance || return nothing
    d = li.def
    return d isa Method ? d.module : d isa Module ? d : nothing
end
istw(m) = m !== nothing && nameof(Base.moduleroot(m)) === :TraitWorld
outer = Dict{String,Int}(); inner = Dict{String,Int}(); chain = Dict{String,Int}(); deep = Dict{String,Int}(); n = 0
for ips in samples
    global n += 1
    frs = Base.StackTraces.StackFrame[]
    for ip in ips; append!(frs, lookup(ip)); end
    tw = [fr for fr in frs if !fr.from_c && istw(modof(fr))]      # innermost first
    if isempty(tw)
        outer["(not the library)"] = get(outer, "(not the library)", 0) + 1
        continue
    end
    o = string(tw[end].func); i = string(tw[1].func)
    # the library's frames from the outermost in, three deep, and the first frame below them (C or Julia)
    c = join((string(f.func) for f in reverse(tw)[1:min(end, 3)]), " > ")
    k = findfirst(f -> f === tw[1], frs)
    below = k === nothing || k == 1 ? "" : string(" | ", frs[k-1].func)
    chain[c * below] = get(chain, c * below, 0) + 1
    if string(tw[end].func) == "_strict_at_load!"
        d = join((string(f.func, f.inlined ? "[i]" : "", "@", basename(string(f.file)), ":", f.line) for f in frs[1:min(end, 6)]), " < ")
        deep[d] = get(deep, d, 0) + 1
    end
    outer[o] = get(outer, o, 0) + 1
    inner[i] = get(inner, i, 0) + 1
end
open(OUT * ".summary", "w") do io
    println(io, "load_profile: ", Base.GIT_VERSION_INFO.commit_short, " strict ", get(ENV, "JULIA_TW_STRICT", "0"),
            " wall ", round(wall; digits = 1), " ms, samples ", n, " at ", delay_ns ÷ 1000, " us")
    println(io, "## by the outermost TraitWorld frame")
    for (k, v) in sort!(collect(outer); by = last, rev = true); println(io, rpad(v, 7), k); end
    println(io, "## by the chain")
    for (k, v) in sort!(collect(chain); by = last, rev = true)[1:min(end, 60)]; println(io, rpad(v, 7), k); end
    println(io, "## strict at load: the innermost frames")
    for (k, v) in sort!(collect(deep); by = last, rev = true)[1:min(end, 40)]; println(io, rpad(v, 7), k); end
    println(io, "## by the innermost TraitWorld frame")
    for (k, v) in sort!(collect(inner); by = last, rev = true)[1:min(end, 40)]; println(io, rpad(v, 7), k); end
end
println(read(OUT * ".summary", String))
