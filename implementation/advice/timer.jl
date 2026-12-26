const OUT = open(ARGS[1], "w")
function least(f::F, args...) where {F}
    r = Ref(args); f(args...); n = 1
    while (@elapsed for _ in 1:n; Base.donotdelete(f(r[]...)); end) < 1e-3 && n < 2^24     # (kept, and read anew: else the loop is folded away)
        n *= 2
    end
    best = Inf
    for _ in 1:25; t = @elapsed for _ in 1:n; Base.donotdelete(f(r[]...)); end; best = min(best, t / n); end
    return 1e9 * best
end
const SINK = Ref{Any}(0)
say(name, f, args...) = (SINK[] = f(args...); println(OUT, name, "\t", round(Base.invokelatest(least, f, args...); digits = 2)); flush(OUT))
v(n) = [sin(i) for i in 1:n]
