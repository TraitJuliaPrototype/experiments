using TraitWorld, InteractiveUtils
@trait Law begin
    force(l::Law, x::Float64)::Float64
end
struct Spring; k::Float64; end; struct Well; g::Float64; end
force(s::Spring, x::Float64)::Float64 = -s.k * x; force(w::Well, x::Float64)::Float64 = -w.g
@implement Law Spring; @implement Law Well
const CF = Callable{Tuple{Float64},Float64}
one(l::Dynamic{Law}, x::Float64) = force(l, x)
two(f::Dynamic{CF}, x::Float64) = f(x)
f = x -> 0.5x
a = Dynamic{Law}(Spring(2.0)); b = Dynamic{CF}(f)
one(a, 1.0); two(b, 1.0)
for (g, v) in ((one, a), (two, b))
    println("=== ", g); display(code_typed(g, Tuple{typeof(v), Float64}))
    code_llvm(stdout, g, Tuple{typeof(v), Float64}; debuginfo=:none)
end
loop1(l, x) = (s = 0.0; for y in x; s += one(l, y); end; s)
loop2(l, x) = (s = 0.0; for y in x; s += two(l, y); end; s)
x = rand(1000)
for (g, v) in ((loop1, a), (loop2, b)); g(v, x); t = minimum(@elapsed(g(v, x)) for _ in 1:2000); al = @allocated g(v, x); println(g, " ", t*1e6, " ns/call, bytes ", al); end
