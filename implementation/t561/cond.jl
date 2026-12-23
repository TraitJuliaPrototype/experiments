# t561 (E-926): a condition about the set `Q` proved in a function inferred at `Any`, met with what the caller knows of the value, `Union{A,B}`; `B` joins `Q` later.
#     cond.jl <row>
using TraitWorld
struct A; v::Int; end; struct B; v::Float64; end; @trait Q; @implement Q A; struct HU; u::Union{A,B}; end; mutable struct M; u::Union{A,B}; end
Base.@nospecializeinfer @noinline isq(@nospecialize(x)) = x isa Q
Base.@nospecializeinfer isqi(@nospecialize(x)) = x isa Q
Base.@nospecializeinfer @noinline notq(@nospecialize(x)) = !(x isa Q)
Base.@nospecializeinfer @noinline isp(@nospecialize(x), k) = k > 1 && x isa Q
isqm(@nospecialize(x::Q)) = true; isqm(@nospecialize(x)) = false
Base.@nospecializeinfer @noinline isq2(@nospecialize(x), @nospecialize(z)) = x isa Q; Base.@nospecializeinfer @noinline notq2(@nospecialize(x), @nospecialize(z)) = !(x isa Q)
Base.@constprop :aggressive @noinline on(c, y) = c ? y.v : 0
@inline oni(c, y) = c ? y.v : 0; @noinline ona(@nospecialize(c), @nospecialize(y)) = c ? y.v : 0
const ROWS = [
 ("a predicate, not inlined", "h -> (y = h.u; isq(y) ? y.v : 0)"),
 ("a predicate, inlined", "h -> (y = h.u; isqi(y) ? y.v : 0)"),
 ("a predicate's negation", "h -> (y = h.u; notq(y) ? 0 : y.v)"),
 ("a predicate and a flag", "h -> (y = h.u; isp(y, 2) ? y.v : 0)"),
 ("a predicate by methods", "h -> (y = h.u; isqm(y) ? y.v : 0)"),
 ("a predicate of a field", "h -> isq(h.u) ? h.u.v : 0"),
 ("a predicate, ifelse", "h -> (y = h.u; Core.ifelse(isq(y), y, A(0)).v)"),
 ("isa, ifelse", "h -> (y = h.u; Core.ifelse(y isa Q, y, A(0)).v)"),
 ("isa of any, then the union", "h -> (y = Base.inferencebarrier(h.u); y isa Q ? (y::Union{A,B}).v : 0)"),
 ("the union of any, then the set", "h -> (y = Base.inferencebarrier(h.u); y isa Union{A,B} ? (isq(y) ? y.v : 0) : 0)"),
 ("a predicate of two", "h -> (y = h.u; isq2(y, y) ? y.v : 0)"),
 ("a predicate of two, its negation", "h -> (y = h.u; notq2(y, y) ? 0 : y.v)"),
 ("a predicate, passed on", "h -> (y = h.u; on(isq(y), y))"),
 ("a predicate, passed on, inlined", "h -> (y = h.u; oni(isq(y), y))"),
 ("a predicate, passed on in a local", "h -> (y = h.u; c = isq(y); on(c, y))"),
 ("a predicate, passed on as any", "h -> (y = h.u; ona(isq(y), y))"),
 ("a predicate's negation, ifelse", "h -> (y = h.u; Core.ifelse(notq(y), A(0), y).v)"),
 ("a predicate, then a store", "h -> (y = h.u; isq(y) ? Ref{Any}(y)[].v : 0)"),
]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, code = ROWS[parse(Int, ARGS[1])]
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); a, b = HU(A(1)), HU(B(2.5))
print(rpad(name, 36), "inferred ", rpad(Base.code_typed(old, (HU,))[1][2], 24), " before ", ask(old, a), ", ", ask(old, b), "  "); flush(stdout)
@implement Q B
fresh = ask(eval(Meta.parse(code)), b); print("fresh ", fresh, "  "); flush(stdout)
fresh === 2.5 || print("WRONG fresh, expected 2.5  ")
o = ask(old, b); println(isequal(o, fresh) ? "right" : "WRONG after: $o")
