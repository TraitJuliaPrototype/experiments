# a declared function's result, read by a caller in fully typed mode at an open argument (compiler §6.8: no edge): the declaration made again with another result, and a second declared method. Wanted: the caller's
# answer is that of a caller defined now.      julia --project=<TraitWorld> declared.jl
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error)
t(M, c) = try Base.invokelatest(Base.invokelatest(getglobal, M, c)) catch e; first(replace(sprint(showerror, e), "\n" => " "), 90) end
const DEF = "@trait Grow begin gsz(x::Grow)::Int end; struct FX{P}; x::P; end; gsz(w::FX) = 1; @implement Grow FX{P} where {P}; "
for (what, d1, d2, call) in [("at `Any`", "public fd; fd(x::Any)::Int = 1", "fd(x::Any)::String = \"a\"", "fd(r[])"), ("at `Any`, one more method", "public fd; fd(x::Any)::Int = 1", "fd(x::FX)::String = \"a\"", "fd(r[])"),
        ("at a set", "public fd; fd(x::Grow)::Int = 1", "fd(x::Grow)::String = \"a\"", "fd(r[]::Grow)"), ("at a set, inferred result", "public fd; fd(x::Grow) = 1", "fd(x::Grow) = \"a\"", "fd(r[]::Grow)")]
    M = Module(:D); ev(s) = (try Core.eval(M, Meta.parseall(s)); "" catch e; first(replace(sprint(showerror, e), "\n" => " "), 160) end)
    ev("using TraitWorld; " * DEF); e1 = ev("@enforce_fully_typed @trait_module; $d1; const r = Ref{Any}(FX(3)); c() = $call"); a = t(M, :c); a = t(M, :c); e2 = ev(d2); b = t(M, :c); ev("n() = $call"); n = t(M, :n)
    println(isequal(b, n) ? "PASS " : "FAIL ", rpad(what, 28), a, " then ", b, ", new code ", n, "  ", e1, e2)
end
