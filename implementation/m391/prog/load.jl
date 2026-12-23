# m391 (E-847): a SIGINT to the process group (as a terminal sends it) <delay> s after `using <package>` starts; what the `using`
# gives; the same `using` again; then uses of the members.   setsid julia -t 2,0 load.jl <PI|RP|Pkg (no member, any build)> <delay, 0 for none>
const P = Symbol(ARGS[1]); const D = parse(Float64, ARGS[2])
Base.exit_on_sigint(false); ccall(:alarm, Cuint, (Cuint,), 150)  # (a `timeout` would be in the group, or lose it)
short(e) = first(replace(sprint(showerror, e), '\n' => ' '), 100)
const go = Threads.Atomic{Bool}(false); const sent = Ref(0.0); const over = Threads.Atomic{Bool}(false)
killer() = (while !go[]; ccall(:usleep, Cint, (Cuint,), 500); GC.safepoint(); end; t = time(); while time() - t < D && !over[]; ccall(:usleep, Cint, (Cuint,), 500); GC.safepoint(); end;
    over[] && return; sent[] = time(); ccall(:kill, Cint, (Cint, Cint), 0, 2))
const kt = D > 0 ? Threads.@spawn(killer()) : nothing
load() = try Core.eval(Main, :(using $P)); "loaded" catch e; "raised " * short(e) end
GC_held() = ccall(:jl_gc_get_finalizers_inhibited, Cint, (Ptr{Cvoid},), C_NULL)
mark(x) = haskey(ENV, "LOAD_MARK") && ccall(:write, Cssize_t, (Cint, Cstring, Csize_t), 2, x, ncodeunits(x))
mark("a\n"); t = time(); while time() - t < 0.3; GC.safepoint(); end
t0 = time(); go[] = true
r1 = try load() catch e; "raised (outside) " * short(e) end; t1 = time(); over[] = true; mark("b\n")
try; D > 0 && wait(kt); sleep(0.2); catch; end; mark("c\n")
r2 = load(); mark("d $r1 | $r2 | finalizers held $(GC_held())\n")
M = Base.invokelatest(getfield, Main, P)
vals = P in (:Pkg, :PV) ? [] : Base.invokelatest(k -> [(M.run1(M.nspf, Val(k)), M.run1(M.nspg, Val(k))) for k in k:k+4], 500)
good(v) = all(r -> startswith(r[1], "raised Impl") && r[2] == "2", v)
kept = P === :PI ? Base.invokelatest(() -> good(M.DURING) && good(M.BLOCKS)) : true
println("load: ", P, " ", D, " s: ", r1, sent[] > 0 ? " $(round(t1 - sent[]; digits = 2)) s after the signal" : " with no signal in $(round(t1 - t0; digits = 2)) s", "; again: ", r2, "; uses ", good(vals) ? "right" : "WRONG $(first(vals, 2))", "; kept in the image ", kept ? "right" : "WRONG")
mark("e\n")
