# W-194 (E-619, p4): the predicate `Compiler.follow_named_instance` probed condition by condition. Each case builds the
# chain of instances the queue would hold (`reached_by`: each instance and the instance whose code reached it), asks
# the predicate about an instance an invoke names, and compares its answer with what the rule of compiler §7.6 says:
#   C1  no instance of the named instance's method stands on the chain: followed
#   C2  one stands on it, but the call's edge (the namer's method to the named method) does not repeat there: followed
#   C3  the edge repeats, the recursion direct: followed where the named signature is no more complex than the
#       caller's, else left
#   C4  the edge repeats through another method: followed where the named signature is no more complex than that of
#       the instance the edge reached before, else left
# with growth by a tuple's length, a nesting, a union and an integer parameter, and shrinking. One line per case:
# the rule's verdict, the predicate's, the instance compared with. Exits 1 where any disagrees.
#     julia --startup-file=no predicate.jl
const CC = Base.Compiler
isdefined(CC, :follow_named_instance) || (println("predicate: this tree has no follow_named_instance"); exit(0))
const W = Base.get_world_counter
mi(f, types...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), types...}, -1, W()))::Core.MethodMatch)
const S = String
const V = Vector{String}
tt(a, pref) = 0
mf(a, pref) = 0
mg(a, pref) = 0
other(x) = 0
fl(x) = 0
nest(x) = 0
uv(::Type{T}, ::Val{N}) where {T, N} = 0
vv(::Val{N}) where {N} = 0

struct Case
    name::String; cond::String
    chain::Vector{Any}        # [instance => the instance that reached it (nothing at a root)], in order
    named::Any; namer::Any
    follow::Bool              # the rule's verdict
    compared::Any             # the instance the rule compares with (nothing where none)
end
cases = Case[]
add!(name, cond, chain, named, namer, follow, compared) = push!(cases, Case(name, cond, chain, named, namer, follow, compared))

let r = mi(other, Int), m = mi(tt, V, Tuple{S})
    add!("C1 holds: the method on no instance of the chain", "C1", Any[r => nothing], m, r, true, nothing)
end
let r = mi(mf, V, Tuple{S}), x = mi(tt, V, Tuple{S}), y = mi(mg, V, Tuple{S, S}), m = mi(tt, V, Tuple{S, S, S})
    add!("C2 holds: tt on the chain, reached from mf; named by mg (the edge mg→tt does not repeat)", "C2",
         Any[r => nothing, x => r, y => x], m, y, true, nothing)
end
let r = mi(tt, V, Tuple{S}), m = mi(tt, V, Tuple{S, S})
    add!("C2 holds: a direct recursion's first step (the root has no caller: no edge before it)", "C2",
         Any[r => nothing], m, r, true, nothing)
end
let r = mi(fl, Int), x = mi(fl, Float64), m = mi(fl, Float32)
    add!("C3 holds: direct, the named no more complex than the caller (Float32 after Float64)", "C3",
         Any[r => nothing, x => r], m, x, true, x)
end
let r = mi(tt, V, Tuple{S}), x = mi(tt, V, Tuple{S, S}), m = mi(tt, V, Tuple{S, S, S})
    add!("C3 fails: direct, a tuple one longer (#57873)", "C3", Any[r => nothing, x => r], m, x, false, x)
end
let r = mi(tt, V, Tuple{S, S, S}), x = mi(tt, V, Tuple{S, S}), m = mi(tt, V, Tuple{S})
    add!("C3 holds: direct, a tuple one shorter", "C3", Any[r => nothing, x => r], m, x, true, x)
end
let r = mi(nest, Int), x = mi(nest, Tuple{Int}), m = mi(nest, Tuple{Tuple{Int}})
    add!("C3 fails: direct, one level deeper", "C3", Any[r => nothing, x => r], m, x, false, x)
end
let r = mi(uv, Type{Int}, Val{1}), x = mi(uv, Type{Union{Int, Val{1}}}, Val{2}), m = mi(uv, Type{Union{Int, Val{1}, Val{2}}}, Val{3})
    add!("C3 fails: direct, a union one component wider", "C3", Any[r => nothing, x => r], m, x, false, x)
end
let r = mi(vv, Val{1}), x = mi(vv, Val{2}), m = mi(vv, Val{3})
    add!("C3 fails: direct, an integer parameter one larger", "C3", Any[r => nothing, x => r], m, x, false, x)
end
let r = mi(vv, Val{3}), x = mi(vv, Val{2}), m = mi(vv, Val{0})
    add!("C3 holds: direct, an integer parameter smaller", "C3", Any[r => nothing, x => r], m, x, true, x)
end
let f1 = mi(mf, V, Tuple{S}), g1 = mi(mg, V, Tuple{S, Int}), f2 = mi(mf, V, Tuple{S, Int, S}), m = mi(mg, V, Tuple{S, Int, S, Int})
    add!("C4 fails: through mf and mg, a tuple one longer than mg's earlier instance's", "C4",
         Any[f1 => nothing, g1 => f1, f2 => g1], m, f2, false, g1)
end
let f1 = mi(mf, V, Tuple{S}), g1 = mi(mg, V, Tuple{S, Int}), f2 = mi(mf, V, Tuple{S, Int, S}), m = mi(mg, V, Tuple{S, Float64})
    add!("C4 holds: through mf and mg, as complex as mg's earlier instance", "C4",
         Any[f1 => nothing, g1 => f1, f2 => g1], m, f2, true, g1)
end

global bad = 0
for c in cases
    q = CC.CompilationQueue(; interp = nothing)
    for (x, from) in c.chain
        q.reached_by[x] = from
    end
    compared, follow = CC.follow_named_instance(q, c.named, c.namer)
    ok = follow == c.follow && compared === c.compared
    ok || (global bad += 1)
    println(rpad(c.cond, 3), " ", ok ? "agree   " : "DISAGREE", " rule: ", c.follow ? "follow" : "leave ", ", code: ",
            follow ? "follow" : "leave ", "; ", c.name, compared === nothing ? "" : "; compared with $(compared.specTypes)")
end
println("predicate: ", length(cases) - bad, " of ", length(cases), " cases agree")
exit(bad == 0 ? 0 : 1)
