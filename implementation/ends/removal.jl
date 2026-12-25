# removal.jl: the reverse: a "yes" given by a relating method while a membership holds, after the membership is taken back
using TraitWorld; const TW = TraitWorld
@trait X; @trait P{A}; struct D; x::Float64; end
t(::Type{T}, x::T) where T = 1; t(a, b) = 0
store(::Val{E}, c) where E = (v = Vector{E}(undef, 1); v[1] = c; 1)
ask(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
@implement X D
@implement P{Int} D
fs = [(n, eval(ex)) for (n, ex) in ("rel X" => :(() -> t(X, D(1.0))), "rel P" => :(() -> t(P, D(1.0))), "store X" => :(() -> store(Val(X), D(1.0))), "store P" => :(() -> store(Val(P), D(1.0))), "isa X" => :(() -> D(1.0) isa X), "isa P" => :(() -> D(1.0) isa P))]
println("held:  ", join([string(n, " ", ask(f)) for (n, f) in fs], ", "))
for S in (X, P{Int}); println("removed ", S, ": ", delete_membership(S, D) !== missing); end
println("old:   ", join([string(n, " ", ask(f)) for (n, f) in fs], ", "))
println("new:   ", ask(() -> Core.eval(Main, :(t(X, D(1.0))))), " ", ask(() -> Core.eval(Main, :(t(P, D(1.0))))))
