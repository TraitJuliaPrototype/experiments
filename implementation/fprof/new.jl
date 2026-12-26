# new.jl (finding 1038): the code that the first `solve` with tolerances makes: every code instance that was not there before, with its own times of inference
# and of code generation (the fields Julia keeps), by method.   ARGS[1]: facts | plain, the policy for the calls shown at the end
using OrdinaryDiffEqTsit5
ode!(d, u, p, t) = (d[1] = -0.5 * u[1]; d[2] = 0.5 * u[1] - 0.1 * u[2]; nothing)
prob() = ODEProblem(ode!, [1.0, 0.0], (0.0, 50.0)); const P = prob()
function all_cis()
    s = IdDict{Core.CodeInstance,Core.MethodInstance}()
    Base.visit(Core.methodtable) do m
        m isa Method || return true
        for mi in Base.specializations(m); mi === nothing && continue; isdefined(mi, :cache) || continue; ci = mi.cache
            while true; s[ci] = mi; isdefined(ci, :next) || break; ci = ci.next; end
        end; true
    end; s
end
all_cis(); before = all_cis()
a = @timed solve(P, Tsit5(); reltol = 1e-8, abstol = 1e-8); after = all_cis()
new = [(ci, mi) for (ci, mi) in after if !haskey(before, ci)]
println("first solve ", round(1e3a.time), " ms, compiling ", round(1e3a.compile_time), "; new code instances ", length(new))
inf(c) = 1e3 * Float64(c.time_infer_self); cmp(c) = 1e3 * Float64(c.time_compile)
println("their own inference ", round(sum(inf(c) for (c, _) in new)), " ms, code generation ", round(sum(cmp(c) for (c, _) in new)), " ms")
d = Dict{Method,Vector{Float64}}(); for (c, mi) in new; v = get!(() -> [0.0, 0.0, 0.0], d, mi.def); v .+= (1, inf(c), cmp(c)); end
println("   n  infer  codegen  method"); for (m, v) in first(sort!(collect(d); by = x -> -(x[2][2] + x[2][3])), 40)
    println(lpad(Int(v[1]), 4), lpad(round(v[2]; digits = 1), 7), lpad(round(v[3]; digits = 1), 8), "   ", m.module, ".", m.name, " ", basename(string(m.file)), ":", m.line); end
println("THE TEN DEAREST"); for (c, mi) in first(sort!(new; by = x -> -(inf(x[1]) + cmp(x[1]))), 10); println(round(inf(c); digits = 1), " ", round(cmp(c); digits = 1), " ", first(string(mi.specTypes), 700)); end
# the element type of keyword arguments: what is left to run
const CC = Base.Compiler; interp = CC.NativeInterpreter(Base.get_world_counter(); (ARGS[1] == "facts" ? (; facts = true) : (;))...)
nt = @NamedTuple{reltol::Float64, abstol::Float64}
for (f, s) in ((pairs, Tuple{nt}), (eltype, Tuple{Type{nt}}), (eltype, Tuple{Type{Tuple{Float64,Float64}}}), (Base._compute_eltype, Tuple{Type{Tuple{Float64,Float64}}}), (Base.promote_typejoin, Tuple{Any,Any}), (Base.typejoin, Tuple{Any,Any}))
    println("== ", f, " ", s, "  ", Base.infer_effects(f, s; interp)); println(Base.code_typed(f, s; interp, debuginfo = :none)[1])
end
