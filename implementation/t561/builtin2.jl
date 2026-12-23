# t561 (E-926): builtin.jl's other rows, written after its run: forms its rows do not reach, and forms as a user writes them. A value known only by the set `Q` at a place that takes a type of Julia's own (`Bool`, `Symbol`, `Int`, ...). Compiled and run while
# that type is not in `Q`, run again after `@implement Q <type>`, compared with a copy compiled then.
#     builtin2.jl <row>   one row (a wrong one may end the process); builtin2.jl count
using TraitWorld
struct A; v::Int; end; struct S2; a::Int; b::Int; end; mutable struct M2; a::Int; end; struct It; first::Any; end; struct IQ; end; struct IU; end; struct IS; end
@trait Q
struct R; q::Q; end
@implement Q A
const IV = Ref{Any}(A(1)); gx = 5; const MEM = Memory{Int}([7, 8, 9]); const REF = Core.memoryrefnew(MEM)
Base.iterate(::IQ) = IV[]::Q; Base.iterate(::IQ, s) = nothing
Base.iterate(::IS) = (1, 1); Base.iterate(::IS, s) = IV[]::Q
g1(x) = 10; @noinline gq(r) = r.q
@eval NEWOC(r) = $(Expr(:opaque_closure, Tuple{Int}, Union{}, Q, true, :(x -> r[])))
const C = Core
const ROWS = [
 ("getfield, the order of four", "r -> getfield(M2(3), :a, r.q, true)", ":not_atomic", "Symbol"),
 ("getfield, the bounds check of four", "r -> getfield(M2(3), :a, :not_atomic, r.q)", "true", "Bool"),
 ("replacefield!, the failure order", "r -> (m = M2(3); replacefield!(m, :a, 3, 4, :not_atomic, r.q); m.a)", ":not_atomic", "Symbol"),
 ("swapfield!, the name", "r -> (m = M2(3); swapfield!(m, r.q, 4); m.a)", ":a", "Symbol"),
 ("modifyfield!, the name", "r -> (m = M2(3); modifyfield!(m, r.q, +, 4); m.a)", ":a", "Symbol"),
 ("memoryrefreplace!, the failure order", "r -> (x = Core.memoryrefnew(Memory{Int}([7])); Core.memoryrefreplace!(x, 7, 8, :not_atomic, r.q, true); Core.memoryrefget(x, :not_atomic, true))", ":not_atomic", "Symbol"),
 ("memoryrefsetonce!, the failure order", "r -> (x = Core.memoryrefnew(Memory{Any}(undef, 1)); Core.memoryrefsetonce!(x, 7, :not_atomic, r.q, true))", ":not_atomic", "Symbol"),
 ("memoryref_isassigned, the order", "r -> Core.memoryref_isassigned(REF, r.q, true)", ":not_atomic", "Symbol"),
 ("sizeof, only its error", "r -> (Core.sizeof(r.q); 1)", "Real", "Type{Real}"),
 ("getglobal's order, its error", "r -> try getglobal(Main, :gx, r.q) catch e; e isa TypeError end", ":bogus", "Symbol"),
 ("a tuple of a type, isa Tuple{Q,Int}", "r -> (r.q, 1) isa Tuple{Q,Int}", "Int", "Type{Int}"),
 ("a tuple of a type, stored", "r -> Ref{Any}((r.q, 1))[]", "Int", "Type{Int}"),
 ("a tuple of a type, asserted", "r -> (Ref{Any}((r.q, 1))[]::Tuple{Q,Int})[2]", "Int", "Type{Int}"),
 ("a field that may be nothing", "r -> (y = (r.q, nothing)[1]; y === nothing ? 0 : y ? 1 : 2)", "true", "Bool"),
 ("an element, any", "r -> any(Q[r.q])", "true", "Bool"),
 ("an element, filter", "r -> length(filter(identity, Q[r.q]))", "true", "Bool"),
 ("an index of a vector", "r -> [7, 8][r.q]", "2", "Int"),
 ("a field by its name", "r -> getproperty(S2(1, 2), r.q)", ":b", "Symbol"),
 ("a function's result", "r -> gq(r) ? 1 : 2", "true", "Bool"),
 ("a comparison's result", "r -> (r.q == r.q) ? 1 : 2", "true", "Bool"),
 ("a new closure's result", "r -> NEWOC(Ref{Union{Bool,A}}(r.q))(1)", "true", "Bool"),
]
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, code, val, joins = ROWS[parse(Int, ARGS[1])]
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); rt0 = Base.code_typed(old, (R,))[1][2]
before = ask(old, R(A(1))); ask(old, R(A(1)))
v = eval(Meta.parse(val)); IV[] = v
try eval(Meta.parse("@implement Q $joins")) catch e; println(rpad(name, 36), "not asked: ", first(split(sprint(showerror, e), '\n'))); exit() end
print(rpad(name, 36), rpad("inferred $rt0, before $before", 44)); flush(stdout)
r = Base.invokelatest(R, v); fresh = ask(eval(Meta.parse(code)), r); print("fresh ", fresh, "  "); flush(stdout)
global gx = 5
o = ask(old, r); println(isequal(o, fresh) ? "right" : "WRONG after: $o")
