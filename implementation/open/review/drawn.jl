# question 5: the 20 methods of draw.py (`takes a union`, of 184), each called at real unions of two and of three types.
#   in $WORK's project:   bash drawn.sh     -> logs/drawn.log
using TraitWorld, TraitTables, TraitMakie, TraitDifferentialEquations
mod(n) = only(m for m in Base.loaded_modules_array() if nameof(m) === n)
const C = mod(:ODECore); const AT = mod(:TraitArrayTools); const TI = mod(:TraitIndexing); const PC = TraitMakie.PlotCore; const TC = TraitTables.TableCore
include(joinpath(ENV["COMP"], "typed/SortedMaps/src/SortedMaps.jl")); const SM = SortedMaps
Base.invokelatest() do
@eval begin
struct Names end
TI.variable_index(::Names, s::Symbol)::Union{Nothing,Int} = s === :x ? 1 : nothing
TI.parameter_index(::Names, s::Symbol)::Union{Nothing,Int} = nothing
@implement TI.IndexProvider{Symbol} Names
mutable struct MyStep{U,T}; const u::U; const t::T; const dt::T; u_modified::Bool; terminated::Bool; n::Int; end
C.step_tstop!(i::MyStep{U,T}, τ::T) where {U,T} = (i.n += 1; nothing)
C.step_terminate!(i::MyStep{U,T}) where {U,T} = nothing
C.step_interp!(i::MyStep{U,T}, out::U, τ::T) where {U,T} = nothing
C.step_dt_reset!(i::MyStep{U,T}) where {U,T} = nothing
C.advance!(i::MyStep{U,T}) where {U,T} = false
C.core_solution(i::MyStep{U,T}) where {U,T} = error("none")
@implement C.CoreIntegrator{U,T} MyStep{U,T} where {U,T}
end
end
flat(e) = first(replace(sprint(showerror, e), r"\s+" => " "), 300)
# the call, at the method drawn
function at(what, line, f, args...; kw...)
    m = try which(f, Tuple{map(Core.Typeof, args)...}) catch e; println("   ", what, ": NO METHOD at these values: ", flat(e)); return end
    here = Int(m.line) == line
    try v = f(args...); println("   ", what, here ? "" : " (ANOTHER METHOD: $(m.file):$(m.line))", ": runs, gives ", first(replace(string(typeof(v)), r"\s+" => " "), 130)); v
    catch e; println("   ", what, here ? "" : " (ANOTHER METHOD: $(m.file):$(m.line))", e isa Union{MethodError,TypeError} ? ": RAISES " : ": other error ", flat(e)); nothing end
end
function all20(n)
    F = n == 2 ? Union{Float64,Float32} : Union{Float64,Float32,Float16}; A = n == 2 ? Union{Int,String} : Union{Int,String,Symbol}
    pickn(E, xs...) = E[xs[i] for i in 1:n]; fs(k = 0) = pickn(F, 1.0 + k, 2.0f0, Float16(3)); fs32(k = 0) = pickn(F, 2.0f0, 1.0 + k, Float16(3)); ps = pickn(A, 1, "a", :b)
    println("== unions of $n types: ", F, ", ", A)
    nofill(du, u, t) = nothing
    U = Vector{F}; P = A
    boxed(S, R, f) = Dynamic{Callable{S,R}}(f)
    f4 = (du, u, p, t) -> (du .= u; nothing)
    base = C.ODEProblem(f4, [1.0, 2.0], (0.0, 1.0), 3)
    prob = at("frontend.jl:162 _remade, with its callbacks anew", 162, C._remade, base, fs(), (0.0, 1.0), ps[1], nothing)
    # a problem at P = the union: by its type
    fn = C._boxed(f4, C.core_no_jacobian, fs(), (0.0, 1.0), 1, nothing, nothing, nothing, C.EnteredCallbacks{U,Float64,Int}())
    pr = C.ODEProblem{F,P,typeof(getfield(fn, :f)),typeof(getfield(fn, :jac))}(getfield(fn, :f), fs(), (0.0, 1.0), ps[2], getfield(fn, :jac), false, nothing, Dynamic{TI.IndexProvider{Symbol}}(Names()), nothing, true, nothing, C.EnteredCallbacks{U,Float64,P}())
    sol = at("core.jl:1021 ODESolution", 1021, C.ODESolution, [0.0, 1.0], [fs(), fs32()], :Success, 1, 0, 7, pr, nothing, Dynamic{TI.IndexProvider{Symbol}}(Names()), [0.0], P[ps[1]], nothing)
    sol isa C.ODESolution || (sol = C.ODESolution{F,P}([0.0, 1.0], [fs(), fs32()], :Success, 1, 0, 7, pr, nothing, Dynamic{TI.IndexProvider{Symbol}}(Names()), [0.0], P[ps[1]], nothing))
    println("      (a solution of ", typeof(sol), ")")
    at("core.jl:1038 times", 1038, AT.times, sol)
    at("core.jl:1104 parameter_values", 1104, TI.parameter_values, sol)
    at("core.jl:1114 getseries", 1114, C.getseries, sol, :x)
    V2 = n == 2 ? Union{Vector{Float64},Vector{Float32}} : Union{Vector{Float64},Vector{Float32},Vector{Int}}; T = F
    us = pickn(V2, [1.0], [1.0f0], [1]); ts = pickn(T, 1.0, 2.0f0, Float16(2))
    pint(u, t) = C.ParamIntegrator{V2,T,P}(u, t, t, ps[1], false, false, nothing, nothing, nothing, Float64[], P[], nothing, nothing)
    for k in 1:n
        pi = pint(us[k], ts[k]); other = us[mod1(k + 1, n)]; t2 = ts[mod1(k + 1, n)]
        at("core.jl:1537 attach!", 1537, C.attach!, pi, MyStep{V2,T}(other, t2, ts[k], false, false, 0), pr)
        at("core.jl:877 add_tstop!", 877, C.add_tstop!, pi, ts[k])
        view = Dynamic{C.IntegratorView{V2,T,P}}(pi)
        seen = Ref{Any}(nothing)
        c0 = (u, t, i) -> (seen[] = (u, t); nothing); aff = i -> nothing; c1 = (u, t, i) -> 1.0
        ev = C.FunctionEventCallback{V2,T,P}(boxed(C.CondSig{V2,T,P}, Float64, c1), boxed(C.AffectSig{V2,T,P}, Nothing, aff), boxed(C.AffectSig{V2,T,P}, Nothing, aff), boxed(C.CondSig{V2,T,P}, Nothing, c0))
        at("core.jl:754 event_initialize!", 754, C.event_initialize!, ev, other, t2, view)
        vc = C.FunctionVectorEventCallback{V2,T,P}(boxed(C.VecCondSig{V2,T,P}, Nothing, (out, u, t, i) -> (out[1] = 1.0; nothing)), boxed(C.VecAffectSig{V2,T,P}, Nothing, (i, s) -> nothing), 1, boxed(C.CondSig{V2,T,P}, Nothing, c0))
        at("core.jl:769 vector_event_condition!", 769, C.vector_event_condition!, vc, [0.0], other, t2, view)
        e = at("core.jl:221 EnteredCallbacks", 221, C.EnteredCallbacks, C.Callback{V2,T,P}[], C.EventCallback{V2,T,P}[ev], C.VectorEventCallback{V2,T,P}[vc])
        e isa C.EnteredCallbacks && at("core.jl:815 _enter_callback!", 815, C._enter_callback!, e, C.ContinuousCallback((u, t, i) -> 1.0, i -> nothing))
    end
    at("core.jl:353 push_step!", 353, C.push_step!, C.Tsit5Steps{F}(), 0.0, 1.0, 1.0, fs(), ntuple(i -> isodd(i) ? fs(i) : fs32(i), 7))
    f3 = boxed(C.CoreRHSSig{F}, Nothing, (du, u, t) -> (du .= u; nothing))
    at("core.jl:633 core_rhs!", 633, C.core_rhs!, C.CoreProblem{F,typeof(f3),typeof(C.core_no_jacobian)}(f3, fs(), (0.0, 1.0), C.core_no_jacobian, false), fs(), fs32(), 0.0)
    jb = at("frontend.jl:115 _jacobian_box", 115, C._jacobian_box, (J, u, p, t) -> nothing, ps[1], fs())
    jb === nothing || at("   its box, called", -1, jb, F[1.0 2.0f0; 1.0 2.0f0], fs(), 0.0)
    TMM = n == 2 ? Union{Nothing,Matrix{Float64}} : Union{Nothing,Matrix{Float64},Matrix{Int}}
    of = C.ODEFunction{Union{typeof(f4),typeof(nofill)},Union{Nothing,typeof(f4)},TMM}(f4, nothing, [1.0 0; 0 1], nothing, nothing)
    at("frontend.jl:40 mass_matrix", 40, C.mass_matrix, of)
    at("PlotCore.jl:50 npoints", 50, PC.npoints, V2[us...])
    for k in 1:n, m in (SM.SortedMap{Int,A}(Pair{Int,A}[i => ps[i] for i in 1:n]), SM.SortedMap{F,A}(Pair{F,A}[fs()[i] => ps[i] for i in 1:n]))
        at("SortedMaps.jl:106 between", 106, SM.between, m, 1, k); at("SortedMaps.jl:92 first", 92, first, m)
    end
    at("TableCore.jl:220 othersummary", 220, TC.othersummary, A[ps...], "c", n, 0, "A")
    at("TraitArrayTools.jl:83 DiffEqArray{E}", 83, AT.DiffEqArray{F}, [fs(), fs32()], [0.0, 1.0])
end
Base.invokelatest(all20, 2); Base.invokelatest(all20, 3)
println("DONE")
