# seg1.jl <row>: compiled before `Bool` joins; the vararg's tuple is made at the set
using TraitWorld
@trait Q; @trait R; struct A end; @implement Q R
mutable struct H; x::Core.All{Q,R}; end; mutable struct HQ; x::Q; end
@noinline g(x) = 0; one_(y) = 0
@noinline va(xs...) = xs; vi(@nospecialize xs...) = (z = 0; for i in 1:length(xs); xs[i] === nothing || (z += 1); end; z)
va2(@nospecialize vals...) = (a = Vector{Any}(undef, length(vals)); for i in 1:length(vals); a[i] = vals[i]; end; a)
const ROWS = [("comprehension", H, "r -> [g(y) for y in Any[r.x]][1]"), ("Any[]", H, "r -> Any[r.x]"), ("Any[], then its element", H, "r -> Any[r.x][1]"), ("an inlined vararg", H, "r -> va2(r.x)[1]"), ("a vararg by index", H, "r -> vi(r.x)"),
  ("a loop", H, "r -> (z = 0; for y in Any[r.x]; z += g(y); end; z)"), ("comprehension, one set", HQ, "r -> [g(y) for y in Any[r.x]][1]"), ("Any[], then its element, one set", HQ, "r -> Any[r.x][1]"), ("two elements", HQ, "r -> length(Any[r.x, r.x])"), ("length", H, "r -> length(Any[r.x])"), ("first", HQ, "r -> first(Any[r.x, 1])")]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, T, code = ROWS[parse(Int, ARGS[1])]; ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); precompile(old, (T,)); ci = Base.code_typed(old, (T,))[1]; print(rpad(name, 34)); flush(stdout)
length(ARGS) > 1 && println(ci)
@implement R Bool
print("fresh ", ask(eval(Meta.parse(code)), T(true))); flush(stdout); println("  old ", ask(old, T(true)))
