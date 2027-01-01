# The place-by-place test against a model (findings 1219, 1258): random declared results, tuples with places of traits, unions and nested tuples among them, and random values, types among their
# elements. Each is asked at a receiver of a known type, at the trait, from a box, and through a place read after the test; and the same compiled code again after each of three memberships, two
# of them a type's. The model: a value is within a result where it is of it, or a tuple whose every element is within its place. What inference says of the call must hold of the value too.
#     julia --project=<TraitWorld> places_random.jl [seed] [programs]      MODEL=isa: a wrong model, Julia's own `isa`, which the checker must find
using TraitWorld, Random
const SEED = parse(Int, get(ARGS, 1, "1")); const N = parse(Int, get(ARGS, 2, "40")); const RNG = Xoshiro(SEED)
pick(x) = x[rand(RNG, 1:length(x))]
within(v, T) = Base.invokelatest(isa, v, T) || get(ENV, "MODEL", "") != "isa" && (T isa Union ? within(v, T.a) || within(v, T.b) : v isa Tuple && T isa DataType && T.name === Tuple.name && places(v, T.parameters))
function places(v, ps)
    va = !isempty(ps) && ps[end] isa Core.TypeofVararg
    (va ? length(v) >= length(ps) - 1 : length(v) == length(ps)) && all(i -> within(v[i], va && i >= length(ps) ? ps[end].T : ps[i]), eachindex(v))
end
place(d) = (r = rand(RNG); r < .45 ? "X" : r < .55 ? "Int" : r < .62 ? "Union{X,Int}" : r < .68 ? "Union{X,Nothing}" : r < .73 ? "Type" : r < .78 ? "Any" : r < .83 ? "Union{Type{Int},S1}" : r < .88 ? "Y" : d == 0 ? "X" : tup(d - 1))
tup(d) = (n = rand(RNG, 1:3); "Tuple{" * join((place(d) for _ in 1:n), ", ") * (rand(RNG) < .2 ? ", Vararg{$(place(0))}" : "") * "}")
result() = (r = rand(RNG); r < .6 ? tup(1) : r < .8 ? "Union{Nothing, $(tup(1))}" : r < .9 ? "Union{Int, $(tup(0)), $(tup(0))}" : "X")
# a value near the result's shape: mostly right, with faults
function near(M, T, d = 3)
    atoms = Any[1, nothing, 1.5, Int, String, Float64, Base.invokelatest(M.S1), Base.invokelatest(M.S2), Vector, Union{Int,String}]
    (rand(RNG) < .08 || d == 0) && return pick(atoms)
    T isa Union && return near(M, rand(RNG, Bool) ? T.a : T.b, d)
    if T isa DataType && T.name === Tuple.name
        ps = collect(Any, T.parameters); !isempty(ps) && ps[end] isa Core.TypeofVararg && (v = pop!(ps).T; append!(ps, Any[v for _ in 1:rand(RNG, 0:2)]))
        rand(RNG) < .04 && push!(ps, Int)
        return ntuple(i -> near(M, ps[i], d - 1), length(ps))
    end
    fit = filter(a -> Base.invokelatest(isa, a, T), atoms); return isempty(fit) || rand(RNG) < .1 ? pick(atoms) : pick(fit)
end
asked = 0; refused = 0; wrong = 0
for n in 1:N
    K = 4; Ts = [result() for _ in 1:K]; name = Symbol(:P, n)
    src = """module $name
    using TraitWorld
    @trait_module
    @trait X begin; end
    @trait Y begin; end
    struct S1; end; struct S2; end
    @implement X S1
    @implement Y S2
    @trait Op begin
        $(join(["op$i(x::Op)::$(Ts[i])" for i in 1:K], "\n"))
    end
    struct H; x::Any; end; struct G; x::Any; end
    $(join(["op$i(h::H) = h.x; op$i(h::G) = h.x" for i in 1:K], "\n"))
    @implement Op H
    @implement Op G
    $(join(["known$i(h::H) = op$i(h); via$i(h::Op) = op$i(h); boxed$i(v::Vector{Op}) = op$i(v[1]); two$i(h::H) = (r = op$i(h); r isa Tuple && !isempty(r) ? (r[1], r) : (r, r))" for i in 1:K], "\n"))
    end"""
    M = Base.with_logger(() -> include_string(Main, src), Base.CoreLogging.NullLogger())
    vals = [Any[near(M, Core.eval(M, Meta.parse(Ts[i]))) for _ in 1:6] for i in 1:K]
    for step in ("", "@implement X Type{Int}", "@implement X S2", "@implement Y Type{String}")
        isempty(step) || Core.eval(M, Meta.parse(step))
        for i in 1:K, v in vals[i]
            T = Core.eval(M, Meta.parse(Ts[i])); want = Base.invokelatest(within, v, T); h = Base.invokelatest(M.H, v)
            for (f, a) in (("known", h), ("via", h), ("boxed", Base.invokelatest(() -> M.Op[h, M.G(v)])), ("two", h))
                g = getglobal(M, Symbol(f, i)); got = try; Base.invokelatest(g, a); catch e; e isa TypeError ? e : rethrow(); end
                global asked += 1; want || (global refused += 1)
                ok = want ? got === (f == "two" ? (v isa Tuple && !isempty(v) ? (v[1], v) : (v, v)) : v) : got isa TypeError
                rt = Base.invokelatest(Base.infer_return_type, g, Tuple{typeof(a)}); ok &= !want || Base.invokelatest(isa, got, rt)
                ok || (global wrong += 1; wrong <= 6 && println("WRONG seed $SEED program $n after `$step`: $f at a result $(Ts[i]), the value $v ($(typeof(v))): the model says $want, got $(got isa TypeError ? "a TypeError" : repr(got)), inferred $rt"))
            end
        end
    end
end
println("seed $SEED: $N programs, $asked answers, $refused refusals asked for, $wrong wrong"); wrong == 0 || exit(1)
