# Gate (findings 481, 485, 455; stage ne9): the order in which a package's entries are checked changes no verdict. A function of
# the module's own that is an entry too is read at its types and, by each caller, at the constants that caller knows; each reading
# has notes of its own. (Kept per method, `e3` passed below, though its every run raises: the check of `o` had ended the notes `e1`'s
# reading left; and `good` was refused after `bad`.) And a recursive call with a literal is right code: Julia is still inferring
# the frame it calls, so the call is not read at its constant.
# (The control: at TraitWorld 9a289eb the gate fails on all three.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n185_bounds_notes_by_constants.jl
using TraitWorld
if !isdefined(TraitWorld, :Bounds)      # (the library as users get it has no engine: the gate again in a process where it is compiled in)
    env = ("JULIA_LOAD_PATH" => string("@:", joinpath(@__DIR__, "..", "ne8b", "prefs-on"), ":@stdlib"), "N185_ENGINE" => "1")
    haskey(ENV, "N185_ENGINE") && (println("n185: FAIL, no engine"); exit(1))
    exit(success(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__)`, env...); stdout, stderr)) ? 0 : 1)
end
const B = TraitWorld.Bounds
const N = Ref(0); const BAD = Ref(0)
function check(src::String, want::Dict{Symbol,Symbol}, orders...)
    for o in orders
        k = N[] += 1
        M = Core.eval(Main, :(module $(Symbol(:Q, k)) end)); Core.eval(M, :(using TraitWorld)); Core.eval(M, :(@trait_module))
        include_string(M, "mutable struct Rec; n::Int; s::String; end\n" * src)
        ms = Method[only(methods(Base.invokelatest(getglobal, M, s))) for s in o]
        r = Base.invokelatest(B.check_bounds, M; ms, root = M)
        got = Dict{Symbol,Symbol}(v.method.name => v.verdict for v in r.verdicts)
        ok = all(s -> got[s] === want[s], o); ok || (BAD[] += 1)
        println(ok ? "  " : "! ", join([string(s, " ", got[s]) for s in o], ", "))
    end
end
O = "o(r::Rec, s::Symbol) = (setproperty!(r, s, \"one\"); nothing)\n"
check(O * "h(r::Rec) = o(r, :n)\ne1(r::Rec) = h(r)\ne3(r::Rec) = h(r)", Dict(:e1 => :refused, :e3 => :refused, :o => :pass), (:e1, :o, :e3), (:o, :e1, :e3), (:e1, :e3, :o))
W = Dict(:good => :pass, :bad => :refused, :o => :pass)
check(O * "good(r::Rec) = o(r, :s)\nbad(r::Rec) = o(r, :n)", W, (:good, :bad), (:bad, :good), (:o, :good, :bad), (:o, :bad, :good), (:bad, :o, :good))
check("o(t::Tuple) = length((1, t...)) > 2 ? push!(Int[], \"x\") : Int[]\none(x::Int) = o((x,))\nmany(x::Int...) = o(x)", Dict(:one => :pass, :many => :refused), (:one, :many), (:many, :one))
R = "f(n::Int, b::Bool)::Int = n <= 0 ? (b ? 1 : 0) : f(n - 1, true) + 1\ng(n::Int, b::Bool)::Int = n <= 0 ? 0 : k(n - 1, true) + 1\nk(n::Int, b::Bool)::Int = n <= 0 ? 1 : g(n - 1, false)\n"
P = Dict(s => :pass for s in (:f, :g, :k, :e, :d))
check(R * "e(x::Int)::Int = f(x, false)\nd(x::Int)::Int = g(x, true)", P, (:e, :f), (:f, :e), (:d, :g, :k), (:k, :d, :g), (:g, :k, :d))
println("n185: ", BAD[] == 0 ? "OK" : "FAIL"); exit(BAD[] == 0 ? 0 : 1)
