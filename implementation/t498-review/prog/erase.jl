# E-876: does an erased method dispatch and return as the method as written? Functions of 1 to 3 methods with random
# signatures (chains, lower bounds, shared variables, the diagonal, varargs, keywords, invariant places), each defined twice:
# at a trait that erases (Er) and at one with the same members that does not (Sh). Every call with members, vectors,
# boxes and other values must choose the same method with the same values. `plain`: the same signatures with each chain cut.
#     erase.jl <seed> <cases>
using TraitWorld, Random
module P
using TraitWorld
export Sh, Er, A, B, C, ar, er
@trait Sh begin; ar(s::Self)::Int; end
@trait Er begin; @default_dynamic; er(s::Self)::Int; end
struct A; end; struct B; end; struct C; end
ar(::A) = 1; ar(::B) = 2; er(::A) = 1; er(::B) = 2
@implement Sh A; @implement Sh B; @implement Er A; @implement Er B
end
using .P
unbox(@nospecialize x) = x isa Core.Dynamic ? getfield(x, 1) : x
unbox(t::Tuple) = map(unbox, t)
vec_(x...) = collect(x)
const VALS = Any[A(), B(), C(), 1, 2.0, nothing, [A()], [B()], P.Union{A,B}[A(), B()], Any[A()], (A(),), (A(), B()), A, B, :boxA, :boxB, :boxB]
# a box given by the caller: of the function's own trait
at(@nospecialize(x), tr) = x === :boxA ? Core.Dynamic{tr}(A()) : x === :boxB ? Core.Dynamic{tr}(B()) : x
function sig(r)
    # chain variables: V1 <: Tr | Any ..., each next below an earlier one or fresh
    vs = String[]; nm = String[]
    for i in 1:rand(r, 1:5)
        v = "V$i"; p = rand(r)
        ub = i > 1 && p < 0.65 ? nm[rand(r, 1:i-1)] : p < 0.92 ? "TR" : rand(r, ["Any", "Union{A,Int}", "Real", "Union{TR,Nothing}"])
        lb = rand(r) < 0.08 ? (i > 1 && rand(r) < 0.6 ? nm[rand(r, 1:i-1)] : "A") : ""
        ub == "Any" && isempty(lb) ? push!(vs, v) : lb == ub ? push!(vs, "$v<:$ub") : push!(vs, isempty(lb) ? "$v<:$ub" : ub == "Any" ? "$v>:$lb" : "$lb<:$v<:$ub"); push!(nm, v)
    end
    if rand(r) < 0.1; push!(vs, "Z>:$(rand(r, nm))"); push!(nm, "Z"); end
    n = rand(r, 1:3); as = String[]
    for i in 1:n
        v = rand(r, nm); q = rand(r)
        push!(as, q < 0.62 ? v : q < 0.72 ? "Vector{$v}" : q < 0.77 ? "Vector{<:$v}" : q < 0.82 ? "Tuple{$v}" : q < 0.86 ? "Type{$v}" : q < 0.9 ? "Union{$v,Nothing}" : q < 0.95 ? "TR" : "Any")
    end
    va = rand(r) < 0.12
    return vs, as, va, rand(r) < 0.12
end
text((vs, as, va, kw), tr, tag) = replace("f(" * join(["x$i::$a" for (i, a) in enumerate(as)], ", ") * (va ? "..." : "") * (kw ? "; k = 0" : "") * ") where {" * join(vs, ", ") * "} = ($tag, (" *
    join(["x$i" for i in 1:length(as)], ", ") * ",)" * (kw ? ", k" : "") * ")", "TR" => tr)
const K = Ref(0)
function defs(texts)
    nm = Symbol("Q", K[] += 1)
    err = redirect_stderr(devnull) do; Base.CoreLogging.with_logger(Base.CoreLogging.NullLogger()) do
        try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n" * join(texts, "\n") * "\nend")); "" catch e; first(sprint(showerror, e), 200) end; end; end
    return Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, nm), :f), err
end
call(f, args, kw) = try unbox(kw ? Base.invokelatest(f, args...; k = 5) : Base.invokelatest(f, args...)) catch e; e isa MethodError ? :methoderror : string(nameof(typeof(e))) end      # (no message: Julia's typeintersect may not end at a chain with cyclic bounds, vanilla_hang.jl)
function main(seed, cases)
    r = Xoshiro(seed); calls = 0; bad = 0; hit = 0; derr = 0; boxed = 0
    for c in 1:cases
        ss = [sig(r) for _ in 1:rand(r, 1:3)]
        haskey(ENV, "TRACE") && (println("case $c"); foreach(x -> println("     ", text(x, "Er", 0)), ss); flush(stdout))
        g, e1 = defs([text(s, "Sh", i) for (i, s) in enumerate(ss)]); h, e2 = defs([text(s, "Er", i) for (i, s) in enumerate(ss)])
        occursin("unhandled TypeVar", e1 * e2) && (derr += 1; continue)
        (isempty(e1) == isempty(e2)) || (println("DEFINE ", [text(s, "Er", 0) for s in ss], "\n   Sh: ", e1, "\n   Er: ", e2); bad += 1; continue)
        isempty(e1) || (derr += 1; continue)
        boxed += length(methods(h)) > length(methods(g))
        n = maximum(length(s[2]) for s in ss); kw = any(s -> s[4], ss); shown = 0
        for t in 1:40
            args = Any[rand(r) < 0.6 ? VALS[rand(r, 1:2)] : rand(r, VALS) for _ in 1:rand(r, 1:n)]
            k = kw && rand(r) < 0.5
            haskey(ENV, "TRACE") && (println(args); flush(stdout))
            a, b = call(g, Any[at(x, Sh) for x in args], k), call(h, Any[at(x, Er) for x in args], k); calls += 1; a isa Tuple && (hit += 1)
            if !(isequal(a, b)) && shown < 1
                shown += 1; bad += 1
                println("DIFF ", args, k ? " k" : "", "   not erased: ", a, "   erased: ", b); foreach(s -> println("     ", text(s, "Er", findfirst(==(s), ss))), ss)
            end
        end
    end
    println("COUNT seed $seed cases $cases: functions with an erased method $boxed, definitions raising $derr, calls $calls, answered $hit, cases that differ $bad")
end
main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
