# (d, finding 622) Codegen reads a value's header as a type's address where no type with a small tag (Bool, Int, String, Symbol, …) is in its type today: `emit_typeof`, `notag`.
#     tag.jl <row>: compiled before the member joins.
using TraitWorld
@trait Q; @trait R; struct A end; struct B end; @implement Q A; struct K{T} end
mutable struct HQ; x::Q; end; mutable struct HA; x::Core.All{Q,R}; end; mutable struct F; x; end; mutable struct HU; x::Union{Q,Nothing}; end; struct HV; x::Vector{Q}; end
@noinline id(@nospecialize(x)) = x; @noinline g(x) = 0; @noinline g(x::R) = 1; g3(x::B) = 2; g3(x) = 3
const FORMS = [("typeof", HQ, "r -> typeof(r.x)"), ("isa the other set", HQ, "r -> r.x isa R"), ("a branch on it", HQ, "r -> (y = r.x; y isa R ? 1 : 2)"), ("an assertion", HQ, "r -> (r.x::R; 1)"), ("a dispatch", HQ, "r -> g(r.x)"),
   ("a parameter", HQ, "r -> K{typeof(r.x)}()"), ("Any[…]", HQ, "r -> Any[r.x][1]"), ("a tuple", HQ, "r -> (r.x, 1)[1]"), ("or nothing, isa", HU, "r -> r.x isa R"), ("a vector's element", HV, "r -> typeof(r.x[1])"),
   ("Any[…], an intersection", HA, "r -> Any[r.x][1]"), ("typeof, an intersection", HA, "r -> typeof(r.x)"), ("a tuple, an intersection", HA, "r -> (r.x, 1)[1]"), ("a vararg, an intersection", HA, "r -> length(Any[r.x])")]
const MEM = [("Bool", "true"), ("Int", "3"), ("String", "\"s\""), ("Symbol", ":a")]
const ROWS = [(f..., m...) for f in FORMS for m in MEM]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, T, code, m, v = ROWS[parse(Int, ARGS[1])]; ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
hold(T, x) = T === HV ? HV(Q[x]) : T(x)
old = eval(Meta.parse(code)); precompile(old, (T,)); print(rpad("$name, $m", 36)); flush(stdout)
eval(Meta.parse("begin; @implement Q $m; @implement R $m; end")); x = eval(Meta.parse(v)); w = ask(eval(Meta.parse(code)), F(T === HV ? Any[x] : x)); print("wanted ", rpad(string(w), 12)); flush(stdout)
h = Base.invokelatest(hold, T, x); fr = ask(eval(Meta.parse(code)), h); o = ask(old, h); println(" old ", o, isequal(fr, w) && isequal(o, w) ? "" : "  WRONG, fresh $fr")
