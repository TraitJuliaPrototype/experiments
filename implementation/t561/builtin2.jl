# t561 (E-926): builtin.jl's other rows, written after its run: forms its rows do not reach, and forms as a user writes them. A value known only by the set `Q` at a place that takes a type of Julia's own (`Bool`, `Symbol`, `Int`, ...). Compiled and run while
# that type is not in `Q`, run again after `@implement Q <type>`, compared with a copy compiled then,
# and that copy with the same code at a field of type `Any`.
#     builtin2.jl <row>   one row (a wrong one may end the process); builtin2.jl count
using TraitWorld
struct A; v::Int; end; struct S2; a::Int; b::Int; end; mutable struct M2; a::Int; end; struct It; first::Any; end; struct IQ; end; struct IU; end; struct IS; end
@trait Q
struct R; q::Q; end; struct RA; q::Any; end; struct IQA; end; struct ISA; end
@implement Q A
const IV = Ref{Any}(A(1)); gx = 5; const MEM = Memory{Int}([7, 8, 9]); const REF = Core.memoryrefnew(MEM)
Base.iterate(::IQ) = IV[]::Q; Base.iterate(::IQ, s) = nothing
Base.iterate(::IS) = (1, 1); Base.iterate(::IS, s) = IV[]::Q
Base.iterate(::IQA) = IV[]; Base.iterate(::IQA, s) = nothing; Base.iterate(::ISA) = (1, 1); Base.iterate(::ISA, s) = IV[]
struct UT; x::Union{Q,Type{String}}; end; g1(x) = 10; @noinline gq(r) = r.q; @noinline tq(t) = t isa Tuple{Q,Int}; @noinline va(xs...) = xs isa Tuple{Q,Int}
@eval NEWOC(r) = $(Expr(:opaque_closure, Tuple{Int}, Union{}, Q, true, :(x -> r[])))
const C = Core
const ROWS = [
 ("splat, a step or nothing", "r -> tuple(IQ()...)", "(3, 2)", "Tuple{Int,Int}"),
 ("splat, twice", "r -> tuple(0, IQ()..., IQ()...)", "(3, 2)", "Tuple{Int,Int}"),
 ("asserted, a pair", "r -> (r.q::Tuple{Any,Any})[1]", "(3, 2)", "Tuple{Int,Int}"),
 ("asserted, a tuple", "r -> (r.q::Tuple)[1]", "(3, 2)", "Tuple{Int,Int}"),
 ("asserted, a pair of an Int", "r -> (r.q::Tuple{Any,Int})[2]", "(3, 2)", "Tuple{Int,Int}"),
 ("isa a pair", "r -> r.q isa Tuple{Any,Any} ? r.q[2] : 0", "(3, 2)", "Tuple{Int,Int}"),
 ("Union{x}, a part a set", "r -> Union{UT(r.q).x}", "Int", "Type{Int}"),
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
 ("a tuple of a type, passed on", "r -> tq((r.q, 1))", "Int", "Type{Int}"),
 ("a tuple of a type, its type", "r -> typeof((r.q, 1)) === Tuple{DataType,Int}", "Int", "Type{Int}"),
 ("a type as a vararg", "r -> va(r.q, 1)", "Int", "Type{Int}"),
 ("a type in a loop", "r -> (s = 0; for x in Q[r.q]; s += (x, 1) isa Tuple{Q,Int} ? 1 : 2; end; s)", "Int", "Type{Int}"),
 ("a type from an iteration", "r -> iterate(Q[r.q]) isa Tuple{Q,Int}", "Int", "Type{Int}"),
 ("a type in a loop, called", "r -> (s = 0.0; for x in Q[r.q]; s += x(2); end; s)", "Float64", "Type{Float64}"),
 ("a type, isa Type", "r -> r.q isa Type ? 1 : 2", "Int", "Type{Int}"),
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
# the expected value: the same code at a field and an iterator that name no set
plain = replace(code, "IQ()" => "IQA()", "IS()" => "ISA()", r"\bQ\[" => "Any[", "NEWOC(Ref{Union{Bool,A}}(r.q))(1)" => "r.q")
want = ask(eval(Meta.parse(plain)), RA(v)); global gx = 5
r = Base.invokelatest(R, v); fresh = ask(eval(Meta.parse(code)), r); print("fresh ", fresh, "  "); flush(stdout)
isequal(fresh, want) || print("WRONG fresh, expected $want  ")
global gx = 5
o = ask(old, r); println(isequal(o, fresh) ? "right" : "WRONG after: $o")
