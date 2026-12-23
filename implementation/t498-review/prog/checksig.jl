# E-877: what the check of a fully typed module accepts, against runs. Random signatures with chains and lower bounds, a body
# that moves values between the arguments; the module enforces the check. Accepted, and a call that the method takes raises a
# MethodError or a TypeError: a wrong acceptance (type asserts, and traits with no same-type operation, whose variables
# share one box, are left out: they are accepted wrongly without a chain too). Refused, and no call of many raises: a refusal of code that may be right.
#     checksig.jl <seed> <cases>
using TraitWorld, Random
module P
using TraitWorld
export Sh, Add, A, B, area, plus, Fam, F1, F2, Boxy
@trait Sh begin; area(s::Self)::Float64; end
@trait Add begin; plus(a::Self, b::Self)::Self; end
struct A; end; struct B; end; abstract type Fam end; struct F1 <: Fam end; struct F2 <: Fam end
mutable struct Boxy{T}; x::T; end
area(::A) = 1.0; area(::B) = 2.0; plus(a::A, ::A) = a; plus(a::B, ::B) = a
@implement Sh A; @implement Sh B; @implement Add A; @implement Add B
end
using .P
const ELS = Any[A, B, F1, F2, Int, String]
const POOL = let v = Any[A(), B(), F1(), F2(), 1, "s"]
    for T in Any[A, B, F1, F2, Int, Union{A,B}, Union{F1,F2}, Fam, Any, Sh, Add, Union{A,Int}]
        xs = [x for x in Any[A(), B(), F1(), F2(), 1, "s"] if x isa T]
        push!(v, T[xs[1]], T[xs[end], xs[1]], Boxy{T}(xs[1]), Boxy{T}(xs[end])); end
    v end
function make(r)
    vs = String[]; nm = String[]; tr = rand(r, ["Add", "Any", "Any"])
    for i in 1:rand(r, 2:4)
        p = rand(r); ub = i > 1 && p < 0.7 ? nm[rand(r, 1:i-1)] : tr
        lb = i > 1 && rand(r) < 0.15 ? nm[rand(r, 1:i-1)] : ""
        v = "V$i"; lb == ub && (lb = "")
        push!(vs, isempty(lb) ? (ub == "Any" ? v : "$v<:$ub") : ub == "Any" ? "$v>:$lb" : "$lb<:$v<:$ub"); push!(nm, v)
    end
    as = String[]; el = Pair{String,String}[]; dst = String[]
    for i in 1:rand(r, 2:3)
        v = rand(r, nm); q = rand(r)
        q < 0.4 ? (push!(as, "Vector{$v}"); push!(el, "x$i[1]" => v); push!(dst, "x$i[1]")) :
        q < 0.6 ? (push!(as, "Boxy{$v}"); push!(el, "x$i.x" => v); push!(dst, "x$i.x")) : (push!(as, v); push!(el, "x$i" => v))
    end
    e() = rand(r, el); a, b = e(), e(); d = isempty(dst) ? first(a) : rand(r, dst); v = rand(r, last.(el))
    body = rand(r, isempty(dst) ? ["$v[$(first(a))]", "take2($(first(a)), $(first(b)))"] :
        ["$d = $(first(a))", "$d = $(first(a))", "$d = $(first(a))", "$v[$(first(a))]", "take2($(first(a)), $(first(b)))", "mk($v, $(first(a)))"])
    tr == "Add" && rand(r) < 0.4 && (body = "plus($(first(a)), $(first(b)))")
    return "function f(" * join(["x$i::$t" for (i, t) in enumerate(as)], ", ") * ")::Int where {" * join(vs, ", ") * "}; $body; return 1; end", length(as), tr
end
const K = Ref(0)
function enforce(def, opt)
    nm = Symbol("Q", K[] += 1)
    err = redirect_stderr(devnull) do; Base.CoreLogging.with_logger(Base.CoreLogging.NullLogger()) do
        try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n$opt\nexport f\n$def\nend")); nothing catch e; e isa LoadError ? e.error : e end; end; end
    return Base.invokelatest(getglobal, Main, nm), err
end
function main(seed, cases)
    r = Xoshiro(seed); c = Dict{String,Int}(); add(k) = c[k] = get(c, k, 0) + 1
    for _ in 1:cases
        def, n, tr = make(r)
        _, err = Base.invokelatest(enforce, def, "@enforce_fully_typed @trait_module"); M, e2 = Base.invokelatest(enforce, def, "")
        e2 === nothing || (add("definition raises in a plain module"); continue)
        f = Base.invokelatest(getglobal, M, :f); ran = 0; bad = nothing
        for t in 1:1500
            args = Any[rand(r, POOL) for _ in 1:n]
            Base.invokelatest(applicable, f, args...) || continue
            args = map(deepcopy, args)
            ran += 1
            try Base.invokelatest(f, args...) catch e; e isa Union{MethodError,TypeError} && (bad = (map(typeof, args), sprint(showerror, e)); break); end
        end
        ran == 0 && (add("no call"); continue)
        m = err === nothing ? "" : sprint(showerror, err)
        k = err === nothing ? (bad === nothing ? "accepted, runs" : "WRONG ACCEPTANCE ($tr)") :
            err isa Union{TypeError,MethodError,ErrorException} && !occursin("fully typed", m) ? "raises an internal error" : bad === nothing ? "refused, no call raises ($tr)" : "refused, a call raises"
        add(k)
        startswith(k, "accepted") || k == "refused, a call raises" || println(k, "  ", def, k[1] == 'W' ? "\n      at $(bad[1]): $(first(bad[2], 160))" : "\n      " * first(replace(m, "\n" => " "), 420))
    end
    for k in sort!(collect(keys(c))); println("COUNT\t", k, "\t", c[k]); end
end
main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
