# The library suite's failure on build 29 (verify.jl, "the call of a function known only by its signature"): a fresh
# closed check reports no members for G10. VARIANT=old redefines `may_discard_trees` to the rule before 4de01164ed.
using TraitWorld
const _CC = Base.Compiler
if get(ENV, "PATCH", "") != ""   # the fix of the counts, evaluated into the compiler from julia-next's source
    for (file, fn) in (("typeinfer.jl", "closed_check("), ("abstractinterpretation.jl", "note_closed_operation!("))
        L = readlines(joinpath(dirname(ENV["PATCH"]), file)); a = findfirst(l -> startswith(l, "function " * fn), L)
        b = a + findfirst(l -> l == "end", L[a:end]) - 1
        include_string(Base.Compiler, join(L[a:b], "\n"))
    end
end
if get(ENV, "VARIANT", "") == "old"
    @eval _CC may_discard_trees(interp::NativeInterpreter) = ccall(:jl_get_type_infer_preserve_ir, Int8, ()) == 0
end
if get(ENV, "VARIANT", "") == "trace"
    @eval _CC function closed_candidates_grew(changed::Bool = false)
        grew = false
        Core.println("  round counts: ", length(CLOSED_CANDIDATE_COUNTS), " sets: ", Base.join(Base.sort([Base.string(k, "=>", v) for (k, v) in CLOSED_CANDIDATE_COUNTS]), "; "))
        for (X, n) in CLOSED_CANDIDATE_COUNTS
            c = closed_candidates(X)
            c === nothing && continue
            (changed ? length(c) != n : length(c) > n) && (grew = true)
        end
        return grew
    end
end
function _closed_members(f, args)
    world = Base.get_world_counter()
    mi = _CC.specialize_method(Base._methods_by_ftype(Base.signature_type(f, args), 1, world)[1])
    res = _CC.closed_check(Any[mi], world, TraitWorld._build_base())
    members = Dict{Any,Vector{Any}}()
    for (X, ms) in res[3]; members[X] = ms; end
    return (; members, rounds = res[4], errors = count(e -> !e[1], res[1]))
end
const G10 = All{Callable{Tuple{Float64}, Float64}, Callable{Tuple{Int}, Float64}}
const G10a = Callable{Tuple{Float64}, Float64}
hh10(x::Float64) = 2x
hh10(x::Int) = 3.0 * x
kk10(x::Float64) = x + 1
kk10(x::Int) = Float64(x)
@noinline boxall10(ds::Vector{Dynamic{G10}}, n::Int) = (s = 0.0; for d in ds; s += d(1.0) + d(n); end; s)
@noinline boxone10(ds::Vector{Dynamic{G10a}}, n::Int) = (s = 0.0; for d in ds; s += d(Float64(n)); end; s)
@noinline callns10(@nospecialize(f::Callable{Tuple{Float64}, Float64}), x::Float64) = f(x)
boxes10(n::Int) = boxall10(Dynamic{G10}[Dynamic{G10}(hh10), Dynamic{G10}(kk10)], n) +
                  boxone10(Dynamic{G10a}[Dynamic{G10a}(hh10), Dynamic{G10a}(kk10)], n) + callns10(hh10, 1.0)
r = _closed_members(boxes10, (Int,))
println("VARIANT=", get(ENV, "VARIANT", "new"), " rounds ", r.rounds, " errors ", r.errors)
for (X, ms) in r.members; println("  ", X, " => ", ms); end
