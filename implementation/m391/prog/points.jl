# m391 (E-845): an interrupt thrown at each point where Julia can throw one, one point at a time (intpoint.c), and what it leaves.
#   julia -t 2,0 points.jl <scenario> trace            the points of a warmed-up run: all, and the distinct stacks
#   julia -t 2,0 points.jl <scenario> run <p> <P> <i>  the interrupt at each P-th distinct point from the p-th, starting with the i-th of those
# After each: the state (counts, depth, lease, …), the same call on another thread (within a limit) and here, a fresh failing
# use here. A process that finds anything wrong prints it and exits 3: the script (points.sh) goes on after that point.
const SC = ARGS[1]; const MODE = ARGS[2]
const TRAIT = SC in ("block", "func", "pass", "refl", "gen", "decl")
const SO = ENV["IP_SO"]; const OFF = parse.(UInt, split(ENV["IP_OFF"], ","); base = 16)  # pages enable consume pending | checks asks notes
if TRAIT
    @eval using RP
    @eval using RP: run1, nsp, nspf, nspg, FW, GW
end
Base.exit_on_sigint(false)
const BASE = UInt(cglobal(:jl_signal_pending)) - OFF[4]
ccall((:ip_init, SO), Cvoid, (UInt, Csize_t, Csize_t, Csize_t, Csize_t, Cint), BASE, OFF[1], OFF[2], OFF[3], OFF[4], parse(Int, get(ENV, "IP_DEPTH", "6")))
function state()
    o = zeros(Int64, 6); ccall((:ip_state, SO), Cvoid, (Ptr{Int64},), o)
    c = length(OFF) < 7 ? [0, 0, 0] : [Int(unsafe_load(Ptr{Int32}(BASE + OFF[5]))), Int(unsafe_load(Ptr{Int32}(BASE + OFF[6]))),
        (p = unsafe_load(Ptr{Ptr{Cvoid}}(BASE + OFF[7])); p == C_NULL ? 0 : length(unsafe_pointer_to_objref(p)::Vector{Any}) ÷ 3)]
    return (checks = c[1], asks = c[2], depth = Int(o[1]), pure = Int(o[2]), lease = Int(o[3]), defer = Int(o[4]), locks = Int(o[5]), notes = c[3])
end
if TRAIT
    @eval fs(x::RP.Grow, y) = 1
    @eval fgen(x::RP.Grow) = RP.gsz(x)
    @eval @generated gg(n) = (RP.gsz; :(run1(nspf, n)))
end
short(e) = "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 46)
want(sc) = sc == "pass" ? "2" : sc in ("plain", "prefl", "pblock") ? "ok" : "raised Impl"
mk(::Val{:block}, k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspf, Val($k)); end))
mk(::Val{:pass}, k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; run1(nspg, Val($k)); end))
mk(::Val{:func}, k) = run1(x -> Base.invokelatest(fs, x, 1), FW(Val(k)))
mk(::Val{:gen}, k) = Base.invokelatest(gg, Val(k))
# reflection infers a use (Julia-level inference, with no runtime lock), then the use runs
mk(::Val{:refl}, k) = (Base.return_types(nspf, (Val{k},)); run1(nspf, Val(k)))
# a declaration of a concrete type that fails its check: made by the library where it stands, with no hook and nothing held
mk(::Val{:decl}, k) = (n = Symbol(:FD, k); isdefined(Main, n) || Core.eval(Main, :(struct $n end; RP.gsz(::$n) = 1.5));
    Core.eval(Main, :(RP.TraitWorld.@implement RP.Grow $n)); "declared")
# plain code: a fresh method's first call; the same after reflection; a block. A chain of four callees
pf4(::Val{k}, x) where {k} = x > 0 ? string(x, k) : "neg"
pf3(v, x) = (s = 0; for i in 1:3; s += length(pf4(v, x + i)); end; s)
pf2(v, x) = pf3(v, x) + sum([pf3(v, i) for i in 1:2])
pf1(v, x) = pf2(v, x) > 0 ? "ok" : "bad"
mk(::Val{:plain}, k) = Base.invokelatest(pf1, Val(k), 1)
mk(::Val{:prefl}, k) = (Base.return_types(pf1, (Val{k}, Int)); Base.invokelatest(pf1, Val(k), 1))
mk(::Val{:pblock}, k) = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; pf1(Val($k), s); end))
call(k) = try mk(Val(Symbol(SC)), k)::String catch e; short(e) end
isint(r) = occursin("Interrupt", r)
name(ip) = (fr = try Base.StackTraces.lookup(Ptr{Cvoid}(ip - 1)) catch; return "?" end; join((string(f.func, ":", f.line) for f in fr), "<"))
stack(ips, n = 9) = join((name(ip) for ip in Iterators.take(Iterators.takewhile(!=(0), ips), n)), " | ")
arm(t) = ccall((:ip_arm, SO), Cvoid, (Clong,), t); disarm() = ccall((:ip_disarm, SO), Clong, ())
function window(t, k)
    r = ""
    try arm(t); r = call(k); catch e; r = short(e); end
    n = disarm()
    return r, n, ccall((:ip_thrown, SO), Clong, ()) != 0
end
function points()
    buf = zeros(UInt, 26 * 200000); n = ccall((:ip_points, SO), Clong, (Ptr{UInt}, Clong), buf, 200000)
    v = [(first = Int(buf[26(i-1)+1]), hits = Int(buf[26(i-1)+2]), ips = buf[26(i-1)+3:26i]) for i in 1:n]
    return sort!(v; by = x -> x.first)
end
say(x...) = (println(x...); flush(stdout))
# warm-up: the scenario, a wait on another thread, the reports
for k in 1:6; call(k); end; fetch(Threads.@spawn call(7)); state(); stack(UInt[0]); window(10^9, 8); window(5, 9); call(10); window(10^9, 11)
ccall((:ip_clear, SO), Cvoid, ())
r, n, _ = window(0, 12); v = points()
if MODE == "trace"
    say("points: ", SC, ": ", n, " points, ", length(v), " distinct stacks; answer ", r, "; state ", state())
    for p in v; say("  ", p.first, " x", p.hits, " ", stack(p.ips)); end
    ccall(:_exit, Cvoid, (Cint,), 0)
end
p, P, i0 = parse.(Int, ARGS[3:5]); sel = v[p:P:end]
ok0 = state(); bad = 0; taken = 0; swallowed = 0
ok0 == (checks = 0, asks = 0, depth = 0, pure = 0, lease = 0, defer = 0, locks = 0, notes = ok0.notes) || say("points: START ", ok0)
fine(r) = startswith(r, want(SC))
lim(f, s) = (t = Threads.@spawn f(); t0 = time(); while !istaskdone(t) && time() - t0 < s; ccall(:usleep, Cint, (Cuint,), 1000); GC.safepoint(); end; istaskdone(t) ? fetch(t) : "NO END")
for i in i0:length(sel)
    k = 1000 + i
    r, m, th = window(sel[i].first, k)
    ips = zeros(UInt, 24); ccall((:ip_hit, SO), Cvoid, (Ptr{UInt},), ips)
    s = state(); w = String[]
    th || (say("points: ", SC, " ", i, " not reached (", sel[i].first, " of ", m, ")"); continue)
    global taken += 1; global swallowed += !isint(r)
    isint(r) || fine(r) || push!(w, "the call: $r")
    isint(r) || push!(w, "SWALLOWED")
    a = lim(() -> call(k), 10); fine(a) || push!(w, "again on another thread: $a")
    if a != "NO END"
        b = call(k); fine(b) || push!(w, "again here: $b")
        c = call(k + 100000); fine(c) || push!(w, "a fresh use here: $c")
        s2 = state()
    else
        s2 = s
    end
    s = (; s..., notes = 0); s2 = (; s2..., notes = 0)
    s == s2 == (; ok0..., notes = 0) || push!(w, "state $(values(s)) then $(values(s2))")
    if !isempty(w)
        say("points: ", SC, " ", i, " at ", sel[i].first, ": ", join(w, "; "), " || ", stack(ips))
        w == ["SWALLOWED"] || (say("points: ", SC, " total ", taken); say("points: ", SC, " next ", i + 1); ccall(:_exit, Cvoid, (Cint,), 3))
    end
end
say("points: ", SC, " total ", taken)
say("points: ", SC, " end: ", p, "/", P, " from ", i0, " of ", length(sel), "; thrown ", taken, ", swallowed ", swallowed)
ccall(:_exit, Cvoid, (Cint,), 0)
