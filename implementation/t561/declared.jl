# t561 (E-926): the meet of two declared results, `Q` and `Union{A,B}`, at an operation of a value known only by both traits. The caller is compiled
# before the traits have a member; then `B` joins `Q`, then a type whose operation returns a `B` joins both traits.
#     declared.jl <row>
using TraitWorld
struct A; v::Int; end; struct B; v::Float64; end
@trait Q; @implement Q A
module Fns; function pk end; end
@trait T1 begin; Fns.pk(x::Self)::Q; end
@trait T2 begin; Fns.pk(x::Self)::Union{A,B}; end
struct S; u::Any; end; struct S0; end
struct Hx{V}; x::V; end; const V = Hx{Core.All{T1,T2}}
const ROWS = [("no member yet", "h -> Fns.pk(h.x).v", false), ("no member yet, its value", "h -> Fns.pk(h.x)", false), ("a member that returns an A", "h -> Fns.pk(h.x).v", true)]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, code, first_member = ROWS[parse(Int, ARGS[1])]
Fns.pk(::S0) = A(1); first_member && (@implement T1 S0; @implement T2 S0)
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); precompile(old, (V,)); first_member && ask(old, V(S0()))
print(rpad(name, 36), "inferred ", Base.code_typed(old, (V,))[1][2], "  "); flush(stdout)
@implement Q B
Fns.pk(s::S) = (s.u::Union{A,B})::Q; @implement T1 S; @implement T2 S
r = Base.invokelatest(V, S(B(2.5))); fresh = ask(eval(Meta.parse(code)), r); print("fresh ", fresh, "  "); flush(stdout)
want = endswith(code, ".v") ? 2.5 : B(2.5); fresh === want || print("WRONG fresh, expected $want  ")
o = ask(old, r); println(isequal(o, fresh) ? "right" : "WRONG after: $o")
