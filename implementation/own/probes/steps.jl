# steps.jl <ode|nd>: the first solve, then the same with other functions of the user's; per step: seconds, seconds of compiling, bytes; the instances are counted from --trace-compile (a line `# STEP` between)
const STEPS = Pair{String,Any}[]
mark(s) = (ccall(:jl_, Cvoid, (Any,), Symbol("# STEP ", s)))
macro step(name, ex)
    quote
        println(stderr, "# STEP ", $name); flush(stderr)
        Base.cumulative_compile_timing(true); c0 = Base.cumulative_compile_time_ns()[1]; t0 = time_ns()
        v = $(esc(ex))
        t = (time_ns() - t0) / 1e6; c = (Base.cumulative_compile_time_ns()[1] - c0) / 1e6
        println("STEP\t", $name, "\t", round(t; digits = 1), "\t", round(c; digits = 1)); v
    end
end
if ARGS[1] == "ode"
    @eval using TraitDifferentialEquations
    l1(du, u, p, t) = (du[1] = p[1] * (u[2] - u[1]); du[2] = u[1] * (p[2] - u[3]) - u[2]; du[3] = u[1] * u[2] - p[3] * u[3]; nothing)
    l2(du, u, p, t) = (du[1] = p[1] * (u[2] - u[1]); du[2] = u[1] * (p[2] - u[3]) - 2u[2]; du[3] = u[1] * u[2] - p[3] * u[3]; nothing)
    l3(du, u, p, t) = (du .= .-u .* p; nothing)
    u0 = [1.0, 0.0, 0.0]; p = [10.0, 28.0, 8 / 3]
    prob(f) = ODEProblem(f, u0, (0.0, 10.0), p)
    @step "Tsit5, first" solve(prob(l1), Tsit5())
    @step "Tsit5, a second right-hand side" solve(prob(l2), Tsit5())
    @step "Tsit5, a third" solve(prob(l3), Tsit5())
    @step "Rodas5, first" solve(prob(l1), Rodas5())
    @step "Rodas5, a second right-hand side" solve(prob(l2), Rodas5())
    c1(u, t, i) = u[1] - 5.0; a1(i) = nothing; c2(u, t, i) = u[1] - 6.0; a2(i) = (i.u[1] += 0.0; nothing)
    @step "a callback, first" solve(prob(l1), Tsit5(); callback = ContinuousCallback(c1, a1))
    @step "a second callback" solve(prob(l1), Tsit5(); callback = ContinuousCallback(c2, a2))
    s = solve(prob(l1), Tsit5()); t = minimum(@elapsed(solve(prob(l1), Tsit5())) for _ in 1:50)
    println("RUN\tTsit5, Lorenz to t = 10, ns a right-hand side call\t", round(1e9t / s.stats.nf; digits = 1))
else
    @eval using NetworkDynamics, Graphs, TraitWorld
    @eval import NetworkDynamics: hasf, fftype, pdim, vertexf!, vertexg!, edgef!, edgeg!, VertexDynamics, EdgeDynamics
    for (V, E, k) in ((:V1, :E1, 1.0), (:V2, :E2, 2.0))
        @eval begin
            struct $V end; hasf(::$V) = true; fftype(::$V) = NetworkDynamics.PureStateMap(); pdim(::$V) = 1
            vertexf!(::$V, du, u, ins, p, t) = (du[1] = ins[1][1] - $k * p[1] * u[1]; nothing)
            vertexg!(::$V, out, u, ins, p, t) = (out[1] = u[1]; nothing)
            @implement VertexDynamics $V
            struct $E end; hasf(::$E) = false; fftype(::$E) = NetworkDynamics.PureFeedForward(); pdim(::$E) = 1
            edgef!(::$E, du, u, ins, p, t) = nothing
            edgeg!(::$E, osrc, odst, u, ins, p, t) = (odst[1] = $k * p[1] * (ins[1][1] - ins[2][1]); osrc[1] = -odst[1]; nothing)
            @implement EdgeDynamics $E
        end
    end
    net(v, e) = Network(path_graph(3), VertexModel(; dynamics = v, sym = [:x], outsym = [:o], psym = [:k => 1.0], indim = 1),
                        EdgeModel(; dynamics = e, outsym = (; src = [:s], dst = [:d]), psym = [:g => 1.0], indim = 1))
    run(nw) = (du = zeros(3); nw(du, [1.0, 2.0, 4.0], ones(5), 0.0); du)
    @step "a network, first" run(net(V1(), E1()))
    @step "a second model" run(net(V2(), E2()))
    fv(dx, x, i, p, t) = (dx[1] = i[1] - p[1] * x[1]; nothing); fe(o, a, b, p, t) = (o[1] = p[1] * (a[1] - b[1]); nothing)
    gv(dx, x, i, p, t) = (dx[1] = i[1] - 3p[1] * x[1]; nothing); ge(o, a, b, p, t) = (o[1] = 3p[1] * (a[1] - b[1]); nothing)
    fnet(f, g) = Network(path_graph(3), VertexModel(; f = f, g = StateMask(1:1), dim = 1, pdim = 1, indim = 1), EdgeModel(; g = AntiSymmetric(g), outdim = 1, pdim = 1, indim = 1))
    @step "by functions, first" run(fnet(fv, fe))
    @step "by functions, a second model" run(fnet(gv, ge))
end
