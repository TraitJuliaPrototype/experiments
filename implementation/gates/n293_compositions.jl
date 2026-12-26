# Gate (stage decl, E-985, findings 886 to 893; traits §5.10, §6.8): package A is checked over an open type, package B adds a type or a method, U calls
# A at B's type. A wrong program is refused at A or B, never only at U, and none passes whole and raises; a right one passes, runs and builds.
# The programs are the review's (../decl-review/pairs1.jl to pairs5.jl), those below its findings' own, in one process, in both orders.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n293_compositions.jl
using TraitWorld
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    haskey(ENV, "PAIRS_ENGINE") && (println("FAIL, no engine"); exit(1))
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne10", "prefs-on"), ":@stdlib"), "PAIRS_ENGINE" => "1")
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(abspath(PROGRAM_FILE))`, env...); stdout, stderr)) ? 0 : 1)
end
const TW = TraitWorld
include(joinpath(@__DIR__, "..", "turn", "stated.jl"))
# the rows: a finding => its wrong programs, its right ones (of a file of the review's, or of `extra` below)
const ROWS = [
    886 => ("isempty-partly part-string hash-open write-open write-any read-open show-partly", "isempty-partly-ok trait-copy-ok"),
    887 => ("size-none getindex-none str-none trait-none-length X:dict-none", "X:vec-whole X:dict-whole X:own-container"),
    888 => ("copy-similar copy-similar-pass part-copy", "X:copy-array"),
    889 => ("wide32-half wide32-lt wide32-int wide32c-lt wide32c-int-lt", "fam-same-32-half fam-same-32-add fam-same-32-lt"),
    890 => ("conv-vector conv-tuple conv-up conv-own-int conv-own-float", "conv-own X:conv-open"),
    891 => ("chain+ chain* chain-lit X:chain-vararg", "chain-ok X:chain-vararg-ok"),
    892 => ("trait-write trait-not trait-and trait-copy trait-length trait-get trait-isempty", "trait-write-ok trait-not-ok trait-and-ok trait-length-ok trait-get-ok"),
    893 => ("X:store-float", "X:store-int X:store-floatable")]
const PS = Any[]
long(l) = (m = match(r"^((?:@inline )?[\w.!:+*\-<=()]+?\(.*?\)::.*? where \{.*?\}+) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
longs(s) = join(long.(split(s, '\n')), "\n")
m(n, orders, U, mods...; want = :bad, plain = ()) = push!(PS, (; n, orders, U, mods = Dict(mods...), want, plain))
p(n, W, L, U; want = :bad) = m(n, ["W,L", "L,W"], U, "W" => W, "L" => L; want)
const ALL = Any[]
for i in 1:5
    empty!(PS); include(joinpath(@__DIR__, "..", "decl-review", "pairs$i.jl"))
    append!(ALL, PS)
end
empty!(PS)
# beside the review's: a right type of each kind, a method of any number of values, a method of `convert` at an open target, the stores
bad("X:dict-none", w("(x::Int)::Int", "x"), "export D\nstruct D{K, V} <: AbstractDict{K, V}; a::Dict{K, V}; end", "f(length(D(Dict(1 => 2))))")
const DICT = "export D\nstruct D{K, V} <: AbstractDict{K, V}; a::Dict{K, V}; end\nBase.length(d::D)::Int = length(d.a)\nBase.haskey(d::D{K, V}, k::K)::Bool where {K, V} = haskey(d.a, k)\nBase.getindex(d::D{K, V}, k::K)::V where {K, V} = d.a[k]\n" *
    "Base.get(d::D{K, V}, k, x) where {K, V} = get(d.a, k, x)\nBase.iterate(d::D{K, V}) where {K, V} = iterate(d.a)\nBase.iterate(d::D{K, V}, i::Int) where {K, V} = iterate(d.a, i)"
right("X:dict-whole", w("(x::Int)::Int", "x"), DICT, "f(length(D(Dict(1 => 2))))")
right("X:vec-whole", AV("v[1]", "T"), VEC(), "f(W.H{Int}(Vec([1])))")
right("X:own-container", w("(x::Int)::Int", "x"), "export Bag\nabstract type AbstractBag{T}; end\nstruct Bag{T} <: AbstractBag{T}; a::Vector{T}; end", "f(length(Bag([1]).a))")
right("X:copy-array", w("(v::Vector{T})::Vector{T} where {T}", "copy(v)"), OWN * "Base.copy(v::Vector{Own})::Vector{Own} = Own[v[1]]", "length(f([Own(1)]))")
right("X:conv-open", w("(x::Int)::Int", "x"), OWN * "function Base.convert(::Type{T}, x::Own)::T where {T <: FloatLike}\nreturn oftype(zero(T), x.raw)\nend", "f(Int(convert(Float64, Own(1))))")
bad("X:chain-vararg", w("(x::T)::T where {T <: FloatLike}", "x + x + x"), NUM * "Base.:+(a::My, b::My, c::My, d::My...)::String = \"a\"", "f(My(1.0))")
right("X:chain-vararg-ok", w("(x::T)::T where {T <: FloatLike}", "x + x + x + x"), NUM * "Base.:+(a::My, b::My, c::My, d::My...)::My = a", "f(My(1.0))")
right("X:store-int", w("(v::Vector{T})::Vector{Int} where {T <: IntegerLike}", "(o = zeros(Int, 1); o[1] = v[1]; o)"), "export Own\nstruct Own; raw::Int; end", "length(f([0x01]))")
right("X:store-floatable", w("(v::Vector{T})::Vector{Float64} where {T <: Floatable}", "(o = zeros(1); o[1] = v[1]; o)"), "export Own\nstruct Own; raw::Int; end\nBase.Float64(x::Own)::Float64 = Float64(x.raw)\n@implement Floatable Own", "length(f([Own(1)]))")
bad("X:store-float", w("(v::Vector{T})::Vector{Float64} where {T <: FloatLike}", "(o = zeros(1); o[1] = v[1]; o)"), "export Own\nstruct Own; raw::Int; end", "length(f([1.0]))")

append!(ALL, PS)

unwrap(e) = e isa LoadError ? unwrap(e.error) : e
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
head(b) = startswith(b, "using") ? split(b, '\n'; limit = 2) : ("", b)
# the module's refusal, or nothing
function load(n, body, using_ = "")
    try
        (u, b) = head(body)
        quiet(() -> include_stated(Main, "module $n\nusing TraitWorld\n$using_\n$u\n@enforce_fully_typed @trait_module\n$(longs(b))\nend")); return nothing
    catch e
        return first(replace(sprint(showerror, unwrap(e)), r"\s+" => " "), 300)
    end
end
function outcome(q, order)
    ns = split(order, ',')
    refused = [n => r for (n, r) in [n => load(n, q.mods[n]) for n in ns] if r !== nothing]
    u = load("U", q.U, "using " * join(["..$n" for n in ns], ", "))
    isempty(refused) || return "refused at $(first(refused[1]))", last(refused[1])
    u === nothing || return "refused only at U", u
    go = Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, :U), :go)
    try quiet(() -> Base.invokelatest(go)) catch e; return "passes and raises", first(sprint(showerror, unwrap(e)), 200) end
    a = Base.invokelatest(TW.Bounds.ask_build, Tuple{typeof(go)}, Base.get_world_counter(), TW._build_base())
    return a.state === :builds ? ("runs", "") : ("passes, runs and does not build", string(a.why))
end
fails = 0; count = 0
for (id, (wrong, good)) in ROWS, (names, want) in ((wrong, :bad), (good, :ok)), n in split(names)
    q = ALL[findlast(x -> x.n == n, ALL)]                # (a name of two files: the later one's, whose W passes)
    q.want === want || println("ROW ", n, ": the review's file says ", q.want)
    for order in q.orders
        global count += 1
        s, why = outcome(q, order)
        (want === :ok ? s == "runs" : s in ("refused at W", "refused at L")) && continue
        global fails += 1
        println("FAIL ", id, " ", n, " [", order, "]: ", s, ": ", first(why, 300))
    end
end
println("n293_compositions", fails == 0 ? ": OK ($count programs)" : ": FAILED ($fails of $count)")
exit(fails == 0 ? 0 : 1)
