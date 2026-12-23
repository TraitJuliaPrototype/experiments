# m440-review (E-867): a recursion of a program overflows the stack while the runtime makes types; is a bound asked as before
# afterwards?      over.jl <case> <n>
using TraitWorld; @trait Q; struct HT; x::Int; end; struct Fi{T<:Q}; x::T; end; @implement Q Vector{T} where {T}
struct Node{T}; v::Union{Nothing,Fi{Vector{T}}}; w::T; end; struct Pl{T}; x::T; end; struct Np{T}; v::Union{Nothing,Pl{Vector{T}}}; w::T; end
fi(@nospecialize(H)) = try Core.apply_type(Fi, H); "made" catch e; string(typeof(e)) end
# a recursion with no end that makes a type at each level: with the level as a parameter; the same with a tuple; at every third
# level; with plain types only (`plain`); and with no type of its own at all
const SINK = Ref{Any}(nothing)      # (so that the application is not taken out as dead code)
@noinline lvl(k) = (SINK[] = Node{Val{k}}(nothing, Val(k)); z = lvl(k + 1); (k, z))
@noinline tup(k) = (SINK[] = Node{Tuple{Val{k},Int}}; z = tup(k + 1); (k, z))
@noinline pla(k) = (SINK[] = Np{Tuple{Val{k},Int}}; z = pla(k + 1); (k, z))
@noinline thr(k) = (SINK[] = k % 3 == 0 ? Node{Val{k}} : Int; z = thr(k + 1); (k, z))
@noinline non(k) = (SINK[] = Ref(k); z = non(k + 1); (k, z))
const CS = Dict("level" => lvl, "tuple" => tup, "plain" => pla, "third" => thr, "none" => non)
c = ARGS[1]; i = parse(Int, ARGS[2])
e = try CS[c](1000000i); nothing catch e; typeof(e) end
r = fi(HT); t = fetch(Threads.@spawn fi(HT)); v = try string(typeof(Fi{HT}(HT(1)))) catch e; string(typeof(e)) end
println(rpad(c, 6), " ", i, ": ", e, ", then Fi{HT} ", r, ", in a new task ", t, ", a value ", v, r == "TypeError" ? "   right" : "   WRONG")
