# Question 1, the simpler rule (no list of modules): a declared result binds a caller where (1) the trait's package is the caller's own, (2) it owns the operation's function (who calls `area` has named the trait's package),
# or (3) the caller's signature names the trait. Over the demonstration's steps and the ODE (as probe/edges.jl of the stage): for each piece of trait code in force, the tests it keeps and the absences it rests on,
# by whether that rule would ask for them.     In a folder that holds work/*.csv:  julia --project=<work> q1_rule.jl
const CNT = joinpath(ENV["STAGE"], "count", "steps.jl")
using TraitWorld; include_string(Main, replace(read(CNT, String), "Union{Missing, Float64}" => "Option{Float64}")); using TraitDifferentialEquations
for n in sort!(filter(n -> startswith(string(n), "step_"), names(Main; all = true, imported = false)); by = string); try redirect_stdout(() -> Base.invokelatest(getglobal(Main, n), "visit1.csv"), devnull) catch e; println(n, " ", typeof(e)) end; end
decay!(du, u, p, t) = (@. du = -p * u; nothing)
solve(ODEProblem(decay!, [1.0, 2.0], (0.0, 24.0), [0.1, 0.2]), Tsit5())
const CC = Base.Compiler; root(m) = Base.moduleroot(m)
names_in(@nospecialize(t), out = Base.IdSet{Core.TypeName}()) = (t isa UnionAll ? (names_in(t.var.ub, out); names_in(t.body, out)) : t isa Union ? (names_in(t.a, out); names_in(t.b, out)) : t isa TypeVar ? names_in(t.ub, out) :
    t isa Core.TypeofVararg ? (isdefined(t, :T) && names_in(t.T, out)) : t isa DataType ? (push!(out, t.name); foreach(p -> names_in(p, out), t.parameters)) : nothing; out)
fowner(@nospecialize(ft)) = (ft isa DataType && ft.name === Type.body.name) ? (p = Base.unwrap_unionall(ft.parameters[1]); p isa DataType ? root(p.name.module) : Main) : root((Base.unwrap_unionall(ft)::DataType).name.module)
class(m, X, owned) = root(m.module) === root(X.module) ? "the trait's own package" : owned ? "an operation the trait's package owns" : X in names_in(m.sig) ? "the trait is in the signature" : "only the list of modules"
trait_code(m) = ccall(:jl_method_declares_facts, Cint, (Any,), m) != 0 || ccall(:jl_has_open_set, Cint, (Any,), m.sig) != 0
abs_ = Dict{Any,Int}(); tests = Dict{Any,Int}(); holders = Dict{Any,Int}(); rows = Dict{Any,Int}(); n = 0; read_ = 0; P = typeof(Core.implements)
bump(d, k) = d[k] = get(d, k, 0) + 1
ownsall(X) = (fs = [e[1] for e in X.operations]; !isempty(fs) && all(f -> fowner(f isa Type ? Type{f} : typeof(f)) === root(X.module), fs))
ms = Method[]; Base.visit(m -> (m isa Method && push!(ms, m); true), Core.methodtable)
for m in ms, mi in Base.specializations(m)
    isdefined(mi, :cache) || continue
    ci = mi.cache; live = false
    while true
        if ci.max_world == typemax(UInt); live = true; global n += 1
            es = ci.edges; cs = Set{String}()
            for i in 2:length(es); t = es[i]; es[i-1] === 0 && t isa Type && (u = Base.unwrap_unionall(t)) isa DataType && length(u.parameters) == 3 && u.parameters[1] === P || continue
                x = Base.unwrap_unionall(u.parameters[2]); x isa TypeVar && (x = Base.unwrap_unionall(x.ub)); x = x isa DataType && x.name === Type.body.name ? Base.unwrap_unionall(x.parameters[1]) : x
                x isa TypeVar && (x = Base.unwrap_unionall(x.ub)); x isa DataType && isdefined(x.name, :operations) || continue
                c = class(m, x.name, ownsall(x.name)); bump(abs_, (c, string(x.name.name))); push!(cs, c); end
            for c in cs; bump(holders, c); end
        end
        isdefined(ci, :next) || break; ci = ci.next
    end
    live && trait_code(m) && Base.isdispatchtuple(mi.specTypes) && !occursin("Opaque", string(m.sig)) || continue
    global read_ += 1
    src = try only(Base.code_typed_by_type(mi.specTypes; optimize = true, interp = CC.NativeInterpreter(Base.get_world_counter(); facts = CC.mi_policy_facts(mi))))[1] catch; continue end
    src isa Core.CodeInfo || continue
    for st in src.code
        ex = st isa Expr && st.head === :(=) ? st.args[2] : st
        Meta.isexpr(ex, :call) && ex.args[1] == GlobalRef(Core, :_declared_result) && length(ex.args) >= 5 || continue
        ft = try CC.widenconst(CC.argextype(ex.args[4], src, CC.VarState[])) catch; Any end
        rs = [try CC.widenconst(CC.argextype(a, src, CC.VarState[])) catch; Any end for a in ex.args[5:end]]
        any(t -> ccall(:jl_has_open_set, Cint, (Any,), t) != 0, rs) && (bump(tests, ("a receiver known by its trait", "")); continue)
        Xs = ccall(:jl_operation_sets_of, Any, (Any,), ft); isempty(Xs) && (bump(tests, ("a declared function's", "")); continue)
        best = first(sort!([class(m, X, fowner(ft) === root(X.module)) for X in Xs]; by = c -> findfirst(==(c), ["the trait's own package", "an operation the trait's package owns", "the trait is in the signature", "only the list of modules"])))
        bump(tests, (best, "")); root(m.module) === root(TraitWorld) || bump(rows, (best, string(m.module, ".", m.name, ":", m.line), string(ft), string(rs), string(ex.args[3])))
    end
end
println("code in force: ", n, "; instances of trait code read again: ", read_)
println("tests kept: "); for (k, v) in sort!(collect(tests); by = last, rev = true); println("  ", v, "  ", k[1]); end
for (k, v) in sort!(collect(rows); by = last, rev = true); println("    ", v, "  ", join(first.(k, 200), " | ")); end
println("pieces of code that rest on an absence, by what asks for it: "); for (k, v) in sort!(collect(holders); by = last, rev = true); println("  ", v, "  ", k); end
println("absences: "); for (k, v) in first(sort!(collect(abs_); by = last, rev = true), 30); println("  ", v, "  ", join(k, ": ")); end
