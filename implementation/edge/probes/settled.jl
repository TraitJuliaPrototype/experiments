# a package's check stops at the declaration of a fully typed function (`closed_modular_result`): the result is the declared one, narrowed by what Julia's cache holds of the callee, and no edge names either.
# The check of `h`, the callee's method replaced by one with another result inside the declaration, the check again, beside the same code made at once. wanted: equal.
#     julia --project=<TraitWorld> settled.jl
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error); const TW = TraitWorld
const HOLE = "(abs(Base.inferencebarrier(1)); 2)"
text(r, m) = replace(sprint(show, MIME("text/plain"), r), string(m) => "M", r"Main\.\w+\." => "M.", r":\d+" => "", r"\d+ ms" => "")
get_(M, n) = Base.invokelatest(getglobal, M, n)
ev(M, s) = Core.eval(M, Meta.parseall(s))
function mod(body, more...)
    M = Module(:P); ev(M, "module L; using TraitWorld; @enforce_fully_typed @trait_module; public fd; fd(x::Int)::Union{Int,Float64} = $body; end")
    for x in more; ev(get_(M, :L), x); end
    ev(M, "using TraitWorld; const fd = L.fd; q(x::Int) = x; q(x::Float64) = $HOLE; h(y::Int) = q(fd(y))"); Base.invokelatest(get_(get_(M, :L), :fd), 1); M
end
check(M) = text(Base.invokelatest(TW.fully_typed, get_(M, :h), (Int,); package = true), M)
for (b1, b2) in (("x", "x + 0.5"), ("x + 0.5", "x"))
    M = mod(b1); a = check(M); ev(get_(M, :L), "fd(x::Int)::Union{Int,Float64} = $b2"); Base.invokelatest(get_(get_(M, :L), :fd), 1); b = check(M); N = mod(b1, "fd(x::Int)::Union{Int,Float64} = $b2"); c = check(N)
    println(b == c ? "PASS " : "STALE ", a == c ? "(the edit changes nothing) " : "", b1, " to ", b2, ": ", first(a, 26), " then ", first(b, 26), ", new ", first(c, 26))
end
