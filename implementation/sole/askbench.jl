# how the build's question is asked cheapest: the calls of a module's passing entries, by ways to ask, a fresh process each.  julia askbench.jl <module> <way>
using TraitWorld, Profile
for p in (:TraitTables, :TraitCSV, :TraitMakie, :TraitDifferentialEquations)
    Base.find_package(string(p)) === nothing || (@eval using $p)
end
const N = Symbol(ARGS[1]); const WAY = ARGS[2]; const TW = TraitWorld; const B = TW.Bounds; const CC = B.CC
Base.find_package(string(N)) === nothing || try Base.require(Main, N) catch; end
const T = N in (:TableCore,) ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N in (:PlotCore, :Backend) ? getglobal(TraitMakie, N) : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
r = check_bounds(T); world = Base.get_world_counter(); base = TW._build_base()
sigs = Any[]; for v in r.verdicts; v.verdict === :pass && for s in first(B.calls_out(v, world)); any(x -> x === s, sigs) || push!(sigs, s); end; end
filter!(s -> !CC.has_standin(s) && !B.names_box(s), sigs)
sigs = unique(Any[c for s in sigs for c in something(B.concrete_calls(s), Any[s])])
mis = Any[]
for s in sigs
    mm = first(CC._findsup(s, base, world)); mm === nothing && (mm = first(CC._findsup(s, nothing, world))); mm === nothing || push!(mis, CC.specialize_method(mm))
end
newkeep(; kept = false) = (k = CC.ClosedCheck(base; kept); CC.closed_errors!(k.tables); k)
inc = occursin("c", WAY)        # in the compiler's own world
check(ms, keep) = TW._with_build_settings(() -> inc ? TW._in_compiler(Core.kwcall, world, (; keep), CC.closed_check, ms, world, base) : CC.closed_check(ms, world, base; keep))
bad(errors) = any(((w, e),) -> !(w || e isa CC.TrimVerifier.DeclaredWider || e isa CC.TrimVerifier.NoMethod), errors)
haskey(ENV, "PROF") && (Profile.init(n = 10^7, delay = 0.001); Profile.start_timer())
c0 = Base.cumulative_compile_time_ns(); Base.cumulative_compile_timing(true); t0 = time(); nb = 0; ts = Float64[]
if occursin("1", WAY)            # one check of all the calls
    global k = newkeep(; kept = occursin("k", WAY)); e = check(copy(mis), k)[1]; nb = count(((w, x),) -> bad([(w, x)]), e); println(length(k.codes), " codes")
else
    global k = newkeep(; kept = occursin("k", WAY))
    for mi in mis
        t = time()
        occursin("s", WAY) || (global k = newkeep(; kept = occursin("k", WAY)))        # s: one state for all
        global nb += bad(check(Any[mi], k)[1]); push!(ts, time() - t)
    end
end
c1 = Base.cumulative_compile_time_ns()
println("BENCH\t$N\t$WAY\tcheck $(round(r.seconds; digits = 2)) s\t$(length(mis)) calls in $(round(time() - t0; digits = 2)) s, compiling $(round((c1[1] - c0[1]) / 1e9; digits = 2)) s, not building $nb; first $(isempty(ts) ? "" : round(ts[1]; digits = 2)), slowest $(isempty(ts) ? "" : round.(sort(ts; rev = true)[1:min(4, end)]; digits = 2))")
if haskey(ENV, "PROF")           # where the time of the cold asks goes
    Profile.stop_timer(); Profile.print(IOContext(stdout, :displaysize => (4000, 230)); format = :tree, maxdepth = 60, mincount = 25, noisefloor = 1)
    Profile.print(IOContext(stdout, :displaysize => (400, 220)); format = :flat, sortedby = :overhead, mincount = 40)
    k2 = newkeep(; kept = occursin("k", WAY)); t2 = time(); foreach(mi -> check(Any[mi], k2), mis); println("again, warm: $(round(time() - t2; digits = 2)) s")
end
if isempty(get(ENV, "PROF", "")) && !isempty(ts)
    for i in sortperm(ts; rev = true)[1:min(end, 12)]; println("  ", round(ts[i]; digits = 3), " s  ", first(string(mis[i].specTypes), 200)); end
end
