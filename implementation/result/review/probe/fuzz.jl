# Does the code do what the rule says? Random operations (declared result, member shapes, what the method gives) and callers in a trait module at known types, at the trait, and in a loop.
# Expected at each call: the method's value, where it is within the declared result (a tuple: place by place), else a TypeError. And no caller's value is ever outside the type inference gives its call.    julia fuzz.jl <seed> <programs>
using TraitWorld, Random
const SEED = parse(Int, get(ARGS, 1, "1")); const N = parse(Int, get(ARGS, 2, "150")); const rng = MersenneTwister(SEED)
const DECL = ["Int", "Float64", "String", "Union{Int,Nothing}", "Tuple{Int,Int}", "Tuple{Ty,Int}", "Union{Nothing,Tuple{Ty,Int}}", "Vector{Int}", "Real", "AbstractString", "Ty", "Tuple{Vararg{Int}}", "Tuple{String,Ty}", "Nothing", "Bool", "T", "Tuple{T,Int}", "Vector{T}", "Union{Nothing,T}"]
const VALS = ["1", "1.5", "\"a\"", "nothing", "(1, 2)", "(Int, 1)", "(S1(), 1)", "(1.5, 1)", "[1]", "[1.5]", "S1()", "Int", "true", "(1, 2, 3)", "(\"a\", S1())", "(\"a\", Int)", "Any[1]", "missing", "SubString(\"ab\", 1, 1)", "0x01"]
const FIT = Dict("Int" => ["1", "2"], "Float64" => ["1.5", "2.5"], "String" => ["\"a\""], "Union{Int,Nothing}" => ["1", "nothing"], "Tuple{Int,Int}" => ["(1, 2)"], "Tuple{Ty,Int}" => ["(Int, 1)", "(S1(), 1)"], "Union{Nothing,Tuple{Ty,Int}}" => ["(Int, 1)", "(S1(), 1)", "nothing"],
    "Vector{Int}" => ["[1]"], "Real" => ["1", "1.5", "true", "0x01"], "AbstractString" => ["\"a\"", "SubString(\"ab\", 1, 1)"], "Ty" => ["S1()", "Int"], "Tuple{Vararg{Int}}" => ["(1, 2)", "(1, 2, 3)", "()"], "Tuple{String,Ty}" => ["(\"a\", S1())", "(\"a\", Int)"], "Nothing" => ["nothing"], "Bool" => ["true"])
const FITT = Dict("Int" => "1", "String" => "\"a\"", "S1" => "S1()")
fit(d, tv) = d == "T" ? FITT[tv] : d == "Tuple{T,Int}" ? "($(FITT[tv]), 1)" : d == "Vector{T}" ? "[$(FITT[tv])]" : d == "Union{Nothing,T}" ? rand(rng, ["nothing", FITT[tv]]) : rand(rng, FIT[d])
val(d, tv) = rand(rng) < 0.7 ? fit(d, tv) : rand(rng, VALS)
within(v, D) = D isa Union ? within(v, D.a) || within(v, D.b) : D isa DataType && D.name === Tuple.name && v isa Tuple ?
    (ps = D.parameters; length(ps) == 1 && ps[1] isa Core.TypeofVararg ? all(x -> within(x, ps[1].T), v) : length(ps) == length(v) && all(i -> within(v[i], ps[i]), eachindex(v))) : v isa D
bad = 0; calls = 0; raised = 0; refused = 0
for k in 1:N
    d = rand(rng, DECL); par = occursin(r"\bT\b", d); tv = rand(rng, ["Int", "String", "S1"]); v1, v2 = val(d, tv), val(d, tv)
    body = rand(rng, ["x.v", "x.b ? x.v : x.w", "(x.b && return x.v; x.w)", "Ref{Any}(x.v)[]", "x.b ? $v1 : x.w", "identity(x.v)", "x.b ? $v1 : $v2"])
    M = Module(Symbol(:Z, k)); tr = par ? "Gr{T}" : "Gr"; st = par ? "struct W{T}; v::Any; w::Any; b::Bool; end" : "struct W; v::Any; w::Any; b::Bool; end"
    impl = par ? "@implement Gr{T} W{T} where {T}" : "@implement Gr W"
    src = """
    using TraitWorld
    @trait_module
    @trait Ty begin; nm(x::Ty)::String; end
    struct S1; end; nm(::S1) = "S1"; @implement Ty S1
    nm(::Type{Int}) = "Int"; @implement Ty Type{Int}
    @trait $tr begin; op(x::$tr, i::Int)::$d; end
    $st
    op(x::W, i::Int) = $body
    f1(x::W) = op(x, 1)
    f2(x::Gr) = op(x, 1)
    f3(x::W) = (y = op(x, 1); (y, 1))
    f4(v::Vector) = (r = Any[]; for x in v; push!(r, op(x, 2)); end; r[end])
    f5(x::W) = (y = op(x, 1); y isa Int ? y + 1 : y isa Tuple && !isempty(y) ? y[1] : y)
    f6(t::Tuple) = op(t...)
    f7(x) = (g = () -> op(x, 1); g())
    f8(x::W) = try op(x, 1) catch e; e isa TypeError ? rethrow() : 0 end
    @noinline f9(x) = op(x, 1)
    f10(x::W) = f9(x)
    f11(x::W, b::Bool) = (y = b ? op(x, 1) : op(x, 2); y)
    """
    try Base.with_logger(() -> include_string(M, src), Base.CoreLogging.NullLogger()) catch e; println("program $k: ", first(sprint(showerror, e), 300)); continue end
    e = try include_string(M, impl); nothing catch e; e isa LoadError ? e.error : e end
    W = Base.invokelatest(getglobal, M, :W); par && (W = W{include_string(M, tv)})
    e === nothing || (global refused += 1)
    D0 = e === nothing ? (T = par ? W.parameters[1] : nothing; par ? include_string(M, "let T = $tv; $d end") : include_string(M, d)) : Any
    for (a, b) in ((v1, true), (v2, false)), other in (val(d, tv),)
        x = Base.invokelatest(W, include_string(M, a), include_string(M, other), b)
        plain = Base.invokelatest(getglobal(M, :op), x, 1); ok = Base.invokelatest(within, plain, D0)
        for (f, as, want) in ((:f1, (x,), p -> p), (:f2, (x,), p -> p), (:f3, (x,), p -> (p, 1)), (:f4, ([x],), p -> p), (:f5, (x,), p -> p isa Int ? p + 1 : p isa Tuple && !isempty(p) ? p[1] : p), (:f6, ((x, 1),), p -> p), (:f7, (x,), p -> p), (:f8, (x,), p -> p), (:f10, (x,), p -> p), (:f11, (x, true), p -> p), (:f11, (x, false), p -> p))
            f === :f2 && e !== nothing && continue
            F = getglobal(M, f); global calls += 1
            r = try (Base.invokelatest(F, as...),) catch err; err end
            R = Base.invokelatest(Base.infer_return_type, F, Tuple{map(Core.Typeof, as)...})
            r isa Tuple || (global raised += 1)
            right = ok ? (r isa Tuple && isequal(Base.invokelatest(==, r[1], want(plain)), isequal(r[1], want(plain)) ? isequal(r[1], want(plain)) : missing) || (r isa Tuple && isequal(r[1], want(plain)))) : (r isa TypeError || (f === :f2 && r isa ImplementError))
            sound = !(r isa Tuple) || Base.invokelatest(isa, r[1], R)
            (right && sound) || (global bad += 1; bad <= 40 && println("program $k, $f: declared $d", par ? " at T = $tv" : "", ", body `$body`, the method gives ", repr(plain), ok ? " (within)" : " (not within)", "; the caller: ", r isa Tuple ? repr(r[1]) : first(replace(sprint(showerror, r), "\n" => " "), 120), "; inferred ", R, sound ? "" : "  ** OUTSIDE WHAT INFERENCE SAYS **"))
        end
    end
end
println("seed $SEED: $N programs, $refused members refused, $calls calls, $raised raised, $bad not as the rule says")
