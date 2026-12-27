# Why `largest` is 20 times slower at a union held in a struct (E-1019). julia largest.jl     seconds
struct Held; held::Union{Missing,Float64}; end                 # Option as it is being built
struct Flag; has::Bool; val::Float64; end                      # a flag beside the value: isbits
Base.isless(a::Held, b::Held) = (x = a.held; y = b.held; x !== missing && (y === missing || isless(x, y)))
Base.isless(a::Flag, b::Flag) = a.has && (!b.has || isless(a.val, b.val))
function value(v); m = v[1]; @inbounds for i in 2:length(v); isless(m, v[i]) && (m = v[i]); end; m; end          # keeps the element
function index(v); k = 1; @inbounds for i in 2:length(v); isless(v[k], v[i]) && (k = i); end; k; end              # keeps its index
function split(v::Vector{Held}); m = v[1].held; @inbounds for i in 2:length(v); y = v[i].held; isless(m, y) && (m = y); end; Held(m); end   # keeps what is inside
const SINK = Ref{Any}()
timed(f, v) = (t = time_ns(); r = f(v); t = time_ns() - t; SINK[] = r; t / 1e6)
N = 10^6; u = Union{Missing,Float64}[i % 10 == 0 ? missing : (i * 7919 % 10007) / 3 for i in 1:N]
h = Held.(u); g = [Flag(x !== missing, coalesce(x, 0.0)) for x in u]
println("julia ", VERSION, "; isbits: Held ", isbitstype(Held), ", Flag ", isbitstype(Flag))
for (n, f, v) in (("union, the element", value, u), ("held, the element", value, h), ("flag, the element", value, g), ("union, the index", index, u), ("held, the index", index, h), ("flag, the index", index, g), ("held, what is inside", split, h))
    f(v); a = @allocated f(v); println(rpad(n, 24), lpad(round(minimum(timed(f, v) for _ in 1:5); digits = 2), 8), " ms   ", a, " bytes")
end
for (n, v) in (("union", u), ("held", h), ("flag", g)); sort(v); a = @allocated sort(v); println(rpad("sort, " * n, 24), lpad(round(minimum(timed(sort, v) for _ in 1:3); digits = 2), 8), " ms   ", a, " bytes"); end
println("sort, held as the union  ", round(minimum(timed(v -> (w = sort!(Union{Missing,Float64}[x.held for x in v]); Held[Held(x) for x in w]), h) for _ in 1:3); digits = 2), " ms")
