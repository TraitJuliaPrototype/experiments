# trace.jl: what the walk replays for `_setindex!` and `convert` at a membership, with JULIA_MEMBERSHIP_REPLAY_LOG
using TraitWorld
struct D; x::Float64; end; struct D2; x::Float64; end
@trait X; @trait P{A}
stX(c) = (v = Vector{X}(undef, 1); v[1] = c; true); stP(c) = (v = Vector{P}(undef, 1); v[1] = c; true)
ask(f, x) = try f(x) catch e; e isa MethodError ? "MethodError $(e.f) $(typeof(e.args))" : rethrow() end
println("before X ", ask(stX, D(1.0))); println("before P ", ask(stP, D2(1.0)))
missing_edges(f) = (b = Core.methodtable.backedges; r = Any[]; for i in 1:2:length(b); isassigned(b, i) && b[i] === typeof(f).name && (l = b[i+1]; for k in 1:2:length(l); push!(r, l[k]); end); end; r)
show_edges() = for f in (convert, setindex!, Base._setindex!), t in missing_edges(f); occursin("D", string(t)) && println("  missing edge ", t); end
show_edges(); flush(stdout)
println(stderr, "--- @implement X D"); @implement X D
println(stderr, "--- @implement P{Int} D2"); @implement P{Int} D2
println(stderr, "--- end"); println("left:"); show_edges()
println("after X ", ask(stX, D(1.0))); println("after P ", ask(stP, D2(1.0)))
