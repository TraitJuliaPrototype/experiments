# reports.jl <out> : comp's program in a fresh session: for which instances the runtime asks the library's hook, how long each report takes, what is compiled
# for it, what is printed. The hook is replaced by one that times it (no method of the library is redefined).  PROFILE=1: a sampling profile beside it.
const T0 = time(); using Lab; const T1 = time()
const TW = Base.loaded_modules[Base.PkgId(Base.UUID("7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"), "TraitWorld")]
using Logging
const OUT = ARGS[1]; const PROF = get(ENV, "PROFILE", "") == "1"
struct Sink <: AbstractLogger; said::Vector{String}; end
Logging.min_enabled_level(::Sink) = Logging.Warn; Logging.shouldlog(::Sink, a...) = true; Logging.catch_exceptions(::Sink) = false
Logging.handle_message(s::Sink, l, m, a...; k...) = (push!(s.said, string(m)); nothing)
const SINK = Sink(String[]); const ROWS = Any[]; const HELD = Any[]
function timed(site::Core.SimpleVector)
    n0 = length(SINK.said); c0 = Base.cumulative_compile_time_ns()[1]; t = time_ns()
    try TW._fully_typed_hook(site) finally
        k = get(TW._CHECKS_KEPT, TW._build_base(), nothing); push!(HELD, k === nothing ? 0 : (length(k.codes), length(k.opinsts)))
        push!(ROWS, (site[1], site[2], (time_ns() - t) / 1e9, (Base.cumulative_compile_time_ns()[1] - c0) / 1e9, length(SINK.said) - n0))
    end
    return nothing
end
Base.cumulative_compile_timing(true)
precompile(timed, (Core.SimpleVector,))
ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), timed)
if PROF
    ccall(:jl_profile_init, Cint, (Csize_t, UInt64), 200_000_000, UInt64(2_000_000)) == 0 || error("jl_profile_init")
    ccall(:jl_profile_clear_data, Cvoid, ()); ccall(:jl_profile_start_timer, Cint, (UInt8,), 0) >= 0 || error("timer")
end
const T2 = time(); a = with_logger(() -> Base.invokelatest(report, TEXT), SINK); const T3 = time()
PROF && ccall(:jl_profile_stop_timer, Cvoid, ())
r3(x) = rpad(round(x; digits = 3), 7)
open(OUT * ".reports", "w") do io
    println(io, "load ", r3(T1 - T0), " first ", r3(T3 - T2), " hook calls ", length(ROWS), " distinct ", length(unique(first.(ROWS))), " their time ", r3(sum(r -> r[3], ROWS; init = 0.0)), " warnings ", length(SINK.said))
    seen = Set{Any}()
    for (held, (mi, level, t, c, said)) in zip(HELD, ROWS)
        mi in seen && continue; push!(seen, mi)
        k = get(TW._CHECKS_KEPT, (mi.specTypes, TW._build_base(), false, false), get(TW._CHECKS_KEPT, TW._build_base(), nothing))
        e = get(TW._FT_ERRORS, mi, nothing); rep = e === nothing ? nothing : e.report
        println(io, r3(t), " compile ", r3(c), " level ", level, " warned ", said, " codes ", held === 0 ? length(k.codes) : held, " sites ", rep === nothing ? "-" : length(rep.sites), " nomethod ", rep === nothing ? "-" : length(rep.nomethods),
                " session ", rep === nothing ? "-" : length(rep.session_sites), "  ", mi)
    end
    # how many of the checks' instances are the same in two checks
    n = Dict{Any,Int}(); tot = 0
    for (_, k) in TW._CHECKS_KEPT, mi in unique(Base.Compiler.get_ci_mi(ci) for ci in k.codes); n[mi] = get(n, mi, 0) + 1; tot += 1; end
    # Julia's own code at Julia's own types: the same in every program where it reads no member
    owned(@nospecialize(t), d = 0) = d > 8 || (t isa Union ? owned(t.a, d + 1) && owned(t.b, d + 1) : t isa UnionAll ? owned(t.body, d + 1) : t isa Core.TypeofVararg ? (!isdefined(t, :T) || owned(t.T, d + 1)) :
        !(t isa DataType) || (Base.moduleroot(t.name.module) in (Core, Base) && all(p -> owned(p, d + 1), t.parameters)))
    println(io, "of them Julia's own at Julia's own types ", count(mi -> mi.def isa Method && Base.moduleroot(mi.def.module) in (Core, Base) && owned(mi.specTypes), keys(n)))
    println(io, "instances inferred over all checks ", tot, ", distinct ", length(n))
end
open(io -> foreach(s -> println(io, s, "\n----"), SINK.said), OUT * ".warnings", "w")
println(readline(OUT * ".reports"))
if PROF
    len = ccall(:jl_profile_len_data, Csize_t, ())
    data = copy(unsafe_wrap(Array, ccall(:jl_profile_get_data, Ptr{UInt}, ()), (Int(len),)))
    frames = Dict{UInt,Any}(); look(ip) = get!(() -> Base.StackTraces.lookup(Ptr{Cvoid}(ip)), frames, ip)
    fold = Dict{String,Int}(); start = 1; global start
    for i in eachindex(data)
        (i >= 6 && data[i] == 0 && data[i-1] == 0 && data[i-2] in 1:3) || continue
        fr = String[]
        for ip in Iterators.reverse(@view data[start:i-6]), f in Iterators.reverse(look(ip)); push!(fr, replace(string(f.func, f.from_c ? "@C" : string("@", basename(string(f.file)))), r"[; ]" => "_")); end
        global start = i + 1; s = join(fr, ";"); fold[s] = get(fold, s, 0) + 1
    end
    open(io -> foreach(p -> println(io, p[1], " ", p[2]), sort!(collect(fold); by = last, rev = true)), OUT * ".folded", "w")
end
