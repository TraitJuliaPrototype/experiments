# what a definition and a membership cost, in instructions of the process (perf counts it from outside: deftime.sh takes the difference to the same program without them).
#   julia --project=<TraitWorld> deftime.jl <none|plain|sets|joins|members> <n> <callers>
# plain: methods of a function no code of which names a set. sets: methods at closed types that are no members, of 10 functions with <callers> callers each at a set of its own: each leaves the callers' code and records a pair.
# joins: memberships of types that no method names. members: `sets`, then the memberships of its types, each of which ends (or, before, left) the callers' code.
using TraitWorld; const what = Symbol(ARGS[1]); const n = parse(Int, ARGS[2]); const nc = parse(Int, ARGS[3])
for i in 1:n; @eval struct $(Symbol(:H, i)) end; end
for k in 1:10; g = Symbol(:g, k); S = Symbol(:S, k); @eval @trait $S; @eval $g(x) = 0; @eval $g(x::Vector{T}) where {T<:$S} = 1; for c in 1:nc; f = Symbol(:c, k, :_, c); @eval @noinline $f(r::Base.RefValue{Any}) = $g(r[]::(Vector{T} where T<:$S)) + $c; @eval precompile($f, (Base.RefValue{Any},)); end; end
@eval plain(x) = 0; @eval cplain(r) = plain(r[]::Int); precompile(cplain, (Base.RefValue{Any},))
exs = what === :plain ? [:(plain(x::Val{$i}) = $i) for i in 1:n] : what in (:sets, :members) ? [:($(Symbol(:g, mod1(i, 10)))(x::Vector{$(Symbol(:H, i))}) = $i) for i in 1:n] : Any[]
t = @elapsed for e in exs; Core.eval(Main, e); end
mem = what in (:joins, :members) ? [:(@implement $(Symbol(:S, mod1(i, 10))) $(Symbol(:H, i))) for i in 1:n] : Any[]
u = @elapsed for e in mem; Core.eval(Main, e); end
println("$what $n: definitions $(round(1e6t / max(length(exs), 1), digits = 1)) us each, memberships $(round(1e6u / max(length(mem), 1), digits = 1)) us each")
