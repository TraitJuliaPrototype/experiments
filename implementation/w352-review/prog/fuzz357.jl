# w352-review (E-716): the narrowed cache entry (finding 357) against a cold function. `fuzz357.jl <seed> <seconds>`
# Each trial defines a function of one to four methods over random positions (sets in a Union, a variable's bound, nested,
# in a vararg, behind an alias, `Type{T}`, a static parameter shared by a set's position and a plain one, unspecialized,
# keywords) and calls it at random arguments: warm calls, in a row, on one function whose cache fills; and each call once
# more on a fresh function of the same methods (cold: no entry of its own). Halfway a method is added and a type joins a
# set. The two must agree: the same method's answer, or the same kind of raise. FW, FN fail at Grow, Named.
using RP, TraitWorld, Random
using RP: Grow, FW, GW, GV
@trait Named begin
    nm(x::Named)::String
end
nm(x::GW) = "g"; @implement Named GW{P} where {P}
struct FN{P}; x::P; end
nm(x::FN) = 1; @implement Named FN{P} where {P}
RP.gsz(x::FN) = 3; @implement Grow FN{P} where {P}
const GA = Grow
const GN{T} = Union{Vector{T}, Grow}
const POS = ["x::Grow", "@nospecialize(x::Grow)", "x", "@nospecialize(x)", "x::Union{Grow, Int}", "@nospecialize(x::Union{Grow, Int})",
    "x::Vector{<:Grow}", "@nospecialize(x::Vector{<:Grow})", "x::Type{<:Grow}", "@nospecialize(x::Type{<:Grow})", "x::Tuple{Grow, Any}",
    "@nospecialize(x::Tuple{Any, Grow})", "x::Named", "@nospecialize(x::Named)", "x::T", "@nospecialize(x::T)", "x::Vector{T}", "x::Type{T}",
    "@nospecialize(x::Type{T})", "x::S", "x::Vector{S}", "@nospecialize(x::Type{S})", "x::Int", "x::Function", "@nospecialize(x::Function)",
    "x::GA", "x::GN{S}", "x::Union{Named, Grow}", "@nospecialize(x::AbstractVector)", "x::U", "@nospecialize(x::Union{Nothing, T})", "x::DataType", "x::Type"]
const VA = ["x...", "x::Grow...", "x::Union{Grow, Int}...", "@nospecialize(x...)", "x::T...", "x::Vector{<:Grow}...", "x::S...", "x::Any..."]
function mkmethod(rng, id, nargs)
    ps = [replace(rand(rng, POS), r"\bx\b" => "x$i") for i in 1:nargs]
    if rand(rng) < 0.3; ps[end] = replace(rand(rng, VA), r"\bx\b" => "x$nargs"); end
    s = join(ps, ", "); kw = rand(rng) < 0.15 ? "; k = 1" : ""
    wh = String[]
    occursin(r"\bT\b", s) && push!(wh, rand(rng, ["T<:Grow", "T<:Grow", "T<:Named", "T<:Union{Grow, Int}"]))
    occursin(r"\bS\b", s) && push!(wh, "S")
    occursin(r"\bU\b", s) && (occursin(r"\bT\b", s) ? push!(wh, "U<:Union{T, Vector{T}}") : push!(wh, "U<:Vector{<:Grow}"))
    "FNAME($s$kw)" * (isempty(wh) ? "" : " where {" * join(wh, ", ") * "}") * " = $id"
end
function mkargs(rng, t, nargs, late)
    g() = rand(rng, Any[FW(Val(t)), GW(Val(t)), GV(Val(t)), FN(Val(t)), 1, "s", 0x01, sin, nothing, late])
    one() = (r = rand(rng); r < 0.55 ? g() : r < 0.75 ? (v = g(); [v, v]) : r < 0.9 ? typeof(g()) : (g(), g()))
    Any[one() for _ in 1:nargs + (rand(rng) < 0.25 ? rand(rng, -1:2) : 0)]
end
out(f, args) = try Base.invokelatest(f, args...) catch e
    e isa MethodError ? (e.f === f || nameof(typeof(e.f)) === :kwcall || true ? "MethodError" : "ME?") :
    (n = string(nameof(typeof(e))); n == "ImplementError" ? "Impl:" * match(r"(FW|FN|GW|GV|LV\d*)", sprint(showerror, e)).match : n)
end
define(name, ms) = for m in ms; Core.eval(Main, Meta.parse(replace(m, "FNAME" => name))); end
function main(seed, secs)
    rng = MersenneTwister(seed); t0 = time(); t = 0; ncalls = 0; nraise = 0; bad = 0; nme = 0; hits = 0
    while time() - t0 < secs
        t += 1; id = 1000seed + t
        LV = Symbol(:LV, id); Core.eval(Main, :(struct $LV end)); late = Base.invokelatest(getglobal(Main, LV))
        Core.eval(Main, :(RP.gsz(::$LV) = 5)); Core.eval(Main, :(nm(::$LV) = "l"))
        nargs = rand(rng, 1:3); ms = [mkmethod(rng, k, nargs) for k in 1:rand(rng, 1:4)]
        warm = "w$id"; define(warm, ms); fw = Base.invokelatest(getglobal, Main, Symbol(warm)); hist = Any[]
        for phase in 1:2
            pool = [mkargs(rng, id, nargs, late) for _ in 1:rand(rng, 3:7)]
            for j in 1:10
                a = j <= length(pool) ? pool[j] : rand(rng, pool)
                rng2 = nothing
                r = out(fw, a); push!(hist, a)
                cold = "c$(id)_$(phase)_$j"; define(cold, ms); rc = out(Base.invokelatest(getglobal, Main, Symbol(cold)), a)
                ncalls += 1; nraise += startswith(string(rc), "Impl"); nme += rc == "MethodError"
                if r != rc
                    bad += 1
                    bad <= 6 && println("fuzz: MISMATCH seed $seed trial $t phase $phase call $j: warm $r, cold $rc at (", join(string.(typeof.(a)), ", "), ")\n    ", join(ms, "\n    "),
                                        "\n    before: ", join(["(" * join(string.(typeof.(h)), ", ") * ")" for h in hist[1:end-1]], " "))
                end
            end
            if phase == 1
                m = mkmethod(rng, 50, nargs); push!(ms, m); define(warm, [m])
                Core.eval(Main, :(@implement $(rand(rng, [:Grow, :Named])) $LV))
            end
        end
    end
    println("fuzz: seed $seed: $t functions, $ncalls calls, $nraise raise a member's failure, $nme no method, mismatches $bad")
end
main(parse(Int, ARGS[1]), parse(Float64, ARGS[2]))
