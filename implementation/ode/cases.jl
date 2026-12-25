# ode: the open findings' cases. Each is a small package and a user's call: what the package check says, what the call does, whether it builds.
#     ARMS="base stage" tools-local/onnode.sh -c 8 -m 60G -t 30:00 -- bash <dir>/cases.sh        logs/cases-<arm>.log
# project: TraitWorld
using TraitWorld
const TW = TraitWorld
unwrapped(e) = e isa LoadError ? unwrapped(e.error) : e
text(e) = first(replace(sprint(showerror, unwrapped(e)), r"\s+" => " "), 420)
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
const C = "Callable{Tuple{Int}, Int}"
const HEAD = "using TraitWorld\n@enforce_fully_typed @trait_module\nexport e\n"
# name => (the package, the call's argument, what a plain package defines afterwards)
struct Counter; k::Int; end; (m::Counter)(x::Int) = x + m.k      # (a plain package's callable struct)
const CASES = [
    "922: a helper that makes R{typeof(s)}(s, n) of a value known by its trait" => (HEAD * """
@trait Src begin; tk(s::Src, i::Int)::Int; end
struct Con; u::Int; end
tk(s::Con, i::Int) = s.u
@implement Src Con
struct Twice{S <: Src}; s::S; n::Int; end
tk(s::Twice, i::Int) = tk(s.s, i * s.n)
@implement Src Twice{S} where {S}
twice(s::Src, n::Int) = Twice{typeof(s)}(s, n)
e(x::Int) = (out = Src[Con(x)]; push!(out, twice(out[1], 2)); tk(out[2], 1))
""", 3, nothing),
    "929: a verdict ends at a plain package's `+(::Any, x::Own)`" => (HEAD * "export s\ns(v::Vector{T}, m::T) where {T <: FloatLike} = sum(x -> abs2(x - m), sort(v))", nothing,
        "module Plain; struct Own; end; Base.:+(::Any, ::Own) = 1; end"),
    "929: a number of arguments makes a type" => (HEAD * "total(x::Vector{Float64}) = length(x)\ne(dims::Int...) = total(zeros(dims...))", (2, 2), nothing),
    "927: a callable struct made of a function kept without a signature" => (HEAD * """
struct Pf{F, P}; f::F; p::P; end
(r::Pf)(x) = r.f(x, r.p)
@implement Callable Pf{F, P} where {F, P}
struct Pr{F <: Callable{Tuple{Int}, Int}}; f::F; end
given(k::Callable)::Callable = k isa Dynamic ? unwrap(k)::Callable : k
enter(k::Callable, p) = boxed(given(k), p)
users(k::Callable) = (given(k)::Pf).f::Callable
boxed(f, p::P) where {P} = Pr(Dynamic{Callable{Tuple{Int}, Int}}(Pf(f::Callable{Tuple{Int, P}, Int}, p)))
again(r::Pr, p::P) where {P} = enter(users(getfield(r, :f)), p)
e(x::Int) = (r = again(enter((a, b) -> a + b, 1), 2); r.f(x)::Int)
""", 3, nothing),
    "928: a value of which nothing is declared, called at a stated signature" => (HEAD * """
struct Rec{F}; f::F; end
e(m, x::Int) = (r = Rec(m); (@assume r.f(x)::Int) + 1)
""", (Counter(1), 3), nothing),
]
for (k, (n, (body, x, later))) in enumerate(CASES)
    (isempty(ARGS) || string(k) in ARGS) || continue
    M = Symbol(:K, k); println("CASE ", n)
    r = try quiet(() -> include_string(Main, "module $M\n$body\nend")); "passes" catch err; "refused: " * text(err) end
    println("   check: ", r); isdefined(Main, M) || continue
    m = Base.invokelatest(getglobal, Main, M)
    if x !== nothing
    args = x isa Tuple ? x : (x,); f = Base.invokelatest(getglobal, m, :e)
    println("   runs:  ", try quiet(() -> Base.invokelatest(f, args...)) catch err; "raises " * text(err) end)
    a = try Base.invokelatest(TW.Bounds.ask_build, Tuple{typeof(f), map(typeof, args)...}, Base.get_world_counter(), TW._build_base()) catch err; (state = text(err), why = "") end
    println("   build: ", a.state, " ", first(replace(string(a.why), r"\s+" => " "), 300))
    end
    later === nothing && continue
    quiet(() -> include_string(Main, later))
    v = Base.invokelatest(TW.Bounds.check_bounds, m)
    println("   after ", later, ": ", join([string(q.verdict) for q in v.verdicts], ", "))
end
