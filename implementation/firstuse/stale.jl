using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
t(m, q) = try repr(Base.invokelatest(Base.invokelatest(getglobal, m, q), 3)) catch e; string(nameof(typeof(e))) end
const Q = Dict(:box => "gsz(Dynamic{Grow}(FX(n)))", :set => "viaset(FX(n))", :vec => "(v = Vector{Grow}(undef, 1); v[1] = FX(n); gsz(v[1]))", :arg => "viaset(only(Any[FX(n)]))")
for (name, body) in (("wrong", "1.5"), ("right", "1"), ("right, a call", "Base.inferencebarrier(1)::Int")), asks in ([:vec], [:box, :vec], [:set, :vec], [:vec, :arg], [:box, :set, :vec, :arg]), warm in (false, true)
    m = Module(); ev(s) = Core.eval(m, Meta.parseall(s))
    ev("using TraitWorld; struct FX{P}; x::P; end; @trait Grow begin gsz(x::Grow)::Int end; gsz(w::FX) = $body; @implement Grow FX{P} where {P}; viaset(x::Grow) = gsz(x)")
    for (q, b) in Q; ev("$q(n) = $b"); end
    a = [t(m, q) for q in asks]; warm && [t(m, q) for q in asks]
    ev("gsz(w::FX{Int}) = 3")
    b = [t(m, q) for q in asks]
    println(rpad(name, 14), rpad(join(asks, " "), 18), warm ? " twice " : " once  ", join(a, " "), " | after ", join(b, " "), all(==("3"), b) ? "" : "   STALE")
end
