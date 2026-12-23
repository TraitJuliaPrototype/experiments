# (rule) A union against an intersection with a set: jl_could_join says "no" for good, so `hasintersect` does, and nothing is recorded.     allq.jl <row>
using TraitWorld
@trait Q; abstract type Ad end; struct B <: Ad; v::Int; end; struct A; v::Int; end; @trait R
mutable struct H{T}; x::T; end; mutable struct F; x; end
const AQ = Core.All{Ad,Q}
@noinline g(@nospecialize(x)) = 0; @noinline g(@nospecialize(x::AQ)) = 1
const ROWS = [("isa, a union", Union{A,B}, "r -> r.x isa AQ"), ("isa, or nothing", Union{Nothing,B}, "r -> r.x isa AQ"), ("a branch", Union{Nothing,B}, "r -> (y = r.x; y isa AQ ? y.v : -1)"),
  ("the type alone", B, "r -> r.x isa AQ"), ("an assertion", Union{Nothing,B}, "r -> (r.x::AQ).v"), ("a tuple", Union{Nothing,B}, "r -> (r.x, 1) isa Tuple{AQ,Int}"), ("dispatch", Union{Nothing,B}, "r -> g(r.x)"),
  ("===", Union{Nothing,B}, "r -> r.x === (Ref{AQ}(B(1))[])"), ("a store", Union{Nothing,B}, "r -> (z = Ref{AQ}(); z[] = r.x; z[].v)"), ("two sets", Union{Nothing,B}, "r -> r.x isa Core.All{R,Q}")]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, T, code = ROWS[parse(Int, ARGS[1])]
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); ts = Base.code_typed(old, (H{T},))[1][2]; before = name == "===" ? "" : ask(old, H{T}(B(1)))
print(rpad(name, 18), rpad("$T", 20), "inferred ", rpad(ts, 12), " before ", before); flush(stdout)
name == "===" && precompile(old, (H{T},))
@implement Q B
@implement R B
w = ask(eval(Meta.parse(code)), F(B(1))); print("  wanted ", w); flush(stdout)
fresh = ask(eval(Meta.parse(code)), H{T}(B(1))); print("  fresh ", fresh); flush(stdout)
o = ask(old, H{T}(B(1))); println("  old ", o, isequal(o, w) && isequal(fresh, w) ? "" : "  WRONG")
