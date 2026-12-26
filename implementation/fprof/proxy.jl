# proxy.jl: what each candidate rule would give, written by hand in the source as the compiler would leave it (no compiler change).
#   setfield  a field written at a known object and name with a value of unknown type is the default write (`setproperty!` belongs to the object's type)
#   guess     at a call left to dispatch, the types that the methods of now suggest are tested, and each hit calls at a concrete signature; a miss is dispatched
# ARGS[1]: solve | loops
using OrdinaryDiffEqTsit5, Sink, Profile
const OC = OrdinaryDiffEqTsit5.OrdinaryDiffEqCore
best(g) = (Base.invokelatest(g); b = Inf; t0 = time(); while time() - t0 < 1.0; b = min(b, @elapsed Base.invokelatest(g)); end; 1e3b)
row(n, g) = println(rpad(n, 44), "\t", round(best(g); digits = 4), " ms\t", Base.invokelatest(g))
function where_time(n, g; k = 25)
    Base.invokelatest(g); Profile.init(n = 10^7, delay = 0.0002); Profile.clear(); t0 = time(); @profile while time() - t0 < 1.5; Base.invokelatest(g); end
    data, li = Profile.retrieve(); st = Base.StackTraces.StackFrame[]; leaf = Dict{String,Int}(); tot = 0
    for (i, ip) in enumerate(data)
        if ip == 0; (isempty(st) || (i > 1 && data[i-1] == 0)) && continue
            if any(f -> f.func === :where_time, st); tot += 1; j = findfirst(f -> !f.from_c, st); nm = string(st[j].func, " ", basename(string(st[j].file)), ":", st[j].line, st[1].from_c ? "  <- " * string(st[1].func) : ""); leaf[nm] = get(leaf, nm, 0) + 1; end; empty!(st)
        else append!(st, get(li, ip, Base.StackTraces.StackFrame[])); end
    end
    println("PROFILE ", n, " (", tot, " samples)"); for (a, v) in first(sort!(collect(leaf); by = last, rev = true), k); println("  ", rpad(round(100v / tot; digits = 1), 6), a); end
end
if ARGS[1] == "solve"
    ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing); sca(u, p, t) = -0.5 * u * cos(t)
    long() = solve(ODEProblem(sca, 1.0, (0.0, 5000.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8).u[end]
    short() = solve(ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0)), Tsit5(); reltol = 1e-8, abstol = 1e-8).u[end][1]
    row("scalar, 30,243 steps: as it is", long); row("in place, 84 steps: as it is", short); where_time("in place, 84 steps", short)
    i = init(ODEProblem(sca, 1.0, (0.0, 5.0)), Tsit5()); println("callbacks: ", typeof(i.opts.callback))
    m = only(methods(OC.handle_callbacks!)); src = join(readlines(string(m.file))[m.line:end], "\n"); src = src[1:findfirst("\nend\n", src)[end]]
    a = "integrator.derivative_discontinuity = continuous_modified | discrete_modified"; @assert count(a, src) == 1
    for (n, new) in ("setfield" => "v = continuous_modified | discrete_modified; setfield!(integrator, :derivative_discontinuity, v isa Bool ? v : convert(Bool, v))",
                     "guess" => "v = continuous_modified isa Bool && discrete_modified isa Bool ? continuous_modified | discrete_modified : continuous_modified | discrete_modified; v isa Bool ? setproperty!(integrator, :derivative_discontinuity, v) : setproperty!(integrator, :derivative_discontinuity, v)",
                     "typed (the bound)" => "integrator.derivative_discontinuity = (continuous_modified | discrete_modified)::Bool")
        Core.eval(OC, Meta.parse(replace(src, a => new))); row("scalar: $n", long); row("in place: $n", short)
    end
else
    Core.eval(Sink, quote
        weigh_guess(v::Vector{Part}, ::Type{A}, ::Type{B}) where {A,B} = (s = 0.0; for x in v; r = x isa A ? weight(x) : x isa B ? weight(x) : weight(x); s = s isa Float64 && r isa Float64 ? s + r : s + r; end; s)
        indexed_guess(xs) = (s = 0.0; i = 0; for x in xs; i += 1; p = x isa Int ? i * x : x isa Float64 ? i * x : i * x; s = s isa Float64 ? (p isa Int ? s + p : p isa Float64 ? s + p : s + p) : s + p; end; s)
        indexed_tuple(xs) = (s = 0.0; i = 0; for x in xs; i += 1; s += i * x; end; s)      # (the tuple of `enumerate` never made: what any repair of tuples can give)
    end)
    struct Bolt <: Sink.Part; w::Float64; end; struct Nut <: Sink.Part; w::Float64; end; Sink.weight(b::Bolt) = b.w; Sink.weight(n::Nut) = 2n.w
    parts = Sink.Part[isodd(i) ? Bolt(1.0) : Nut(1.0) for i in 1:10_000]; anys = Any[isodd(i) ? i : Float64(i) for i in 1:10_000]; xs = collect(1.0:10_000)
    boxed = (function () k = 0.4; g = x -> -k * x; k = 0.5; return g end)()
    row("two methods: as it is", () -> Sink.weigh(parts)); row("two methods: guess", () -> Sink.weigh_guess(parts, Bolt, Nut))
    row("enumerate over Any: as it is", () -> Sink.indexed(anys)); row("enumerate over Any: no tuple", () -> Sink.indexed_tuple(anys)); row("enumerate over Any: guess, no tuple", () -> Sink.indexed_guess(anys))
    row("map, boxed: as it is", () -> Sink.apply(boxed, xs)); row("map, Any: as it is", () -> Sink.apply(x -> 2x, anys))
    where_time("two methods", () -> Sink.weigh(parts); k = 14); where_time("enumerate over Any", () -> Sink.indexed(anys); k = 18); where_time("map, boxed", () -> Sink.apply(boxed, xs); k = 22); where_time("map, Any", () -> Sink.apply(x -> 2x, anys); k = 18)
end
