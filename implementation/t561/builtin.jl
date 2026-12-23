# t561 (E-926): a value known only by the set `Q` at a place that takes a type of Julia's own (`Bool`, `Symbol`, `Int`, ...). Compiled and run while
# that type is not in `Q`, run again after `@implement Q <type>`, compared with a copy compiled then,
# and that copy with the same code at a field of type `Any`.
#     builtin.jl <row>   one row (a wrong one may end the process); builtin.jl count
using TraitWorld
struct A; v::Int; end; struct S2; a::Int; b::Int; end; mutable struct M2; a::Int; end; struct It; first::Any; end; struct IQ; end; struct IU; end; struct IS; end
@trait Q
struct R; q::Q; end; struct RA; q::Any; end; struct IQA; end; struct ISA; end
@implement Q A
const IV = Ref{Any}(A(1)); gx = 5; const MEM = Memory{Int}([7, 8, 9]); const REF = Core.memoryrefnew(MEM)
Base.iterate(::IQ) = IV[]::Q; Base.iterate(::IQ, s) = nothing
Base.iterate(::IS) = (1, 1); Base.iterate(::IS, s) = IV[]::Q
Base.iterate(::IQA) = IV[]; Base.iterate(::IQA, s) = nothing; Base.iterate(::ISA) = (1, 1); Base.iterate(::ISA, s) = IV[]
g1(x) = 10
const C = Core
const ROWS = [  # name | code | the value | the type that joins
 ("control: an assertion", "r -> (r.q::Bool) ? 1 : 2", "true", "Bool"),
 ("control: isa", "r -> r.q isa Bool ? 1 : 2", "true", "Bool"),
 ("if", "r -> r.q ? 1 : 2", "true", "Bool"),
 ("if, its error caught", "r -> try (r.q ? 1 : 2) catch; 3 end", "true", "Bool"),
 ("if, no value", "r -> (r.q || error(); 4)", "true", "Bool"),
 ("while", "r -> (n = 0; while r.q; n += 1; n > 2 && break; end; n)", "true", "Bool"),
 ("ifelse", "r -> Core.ifelse(r.q, 1, 2)", "true", "Bool"),
 ("isdefined, a module's name", "r -> isdefined(Main, r.q)", ":gx", "Symbol"),
 ("isdefined, a field's name", "r -> isdefined(S2(1, 2), r.q)", ":a", "Symbol"),
 ("getfield, a tuple's index", "r -> getfield((1, 2), r.q)", "2", "Int"),
 ("getfield, a field's index", "r -> getfield(S2(1, 2), r.q)", "2", "Int"),
 ("getfield, a field's name", "r -> getfield(S2(1, 2), r.q)", ":b", "Symbol"),
 ("getfield, a named tuple's name", "r -> getfield((a = 1, b = 2), r.q)", ":b", "Symbol"),
 ("getfield, a module's name", "r -> getfield(Main, r.q)", ":gx", "Symbol"),
 ("getfield, the bounds check", "r -> getfield((1, 2), 2, r.q)", "true", "Bool"),
 ("getfield, the order", "r -> getfield(M2(3), :a, r.q)", ":not_atomic", "Symbol"),
 ("setfield!, the name", "r -> (m = M2(3); setfield!(m, r.q, 4); m.a)", ":a", "Symbol"),
 ("setfield!, the order", "r -> (m = M2(3); setfield!(m, :a, 4, r.q); m.a)", ":not_atomic", "Symbol"),
 ("fieldtype, the name", "r -> fieldtype(S2, r.q)", ":a", "Symbol"),
 ("fieldtype, the type", "r -> fieldtype(r.q, 1)", "S2", "Type{S2}"),
 ("getglobal, the name", "r -> getglobal(Main, r.q)", ":gx", "Symbol"),
 ("getglobal, the module", "r -> getglobal(r.q, :gx)", "Main", "Module"),
 ("setglobal!, the name", "r -> setglobal!(Main, r.q, 5)", ":gx", "Symbol"),
 ("isdefinedglobal, the name", "r -> isdefinedglobal(Main, r.q)", ":gx", "Symbol"),
 ("get_binding_type, the name", "r -> Core.get_binding_type(Main, r.q)", ":gx", "Symbol"),
 ("isa, the type", "r -> isa(1, r.q)", "Int", "Type{Int}"),
 ("<:, the type", "r -> Int <: r.q", "Int", "Type{Int}"),
 ("sizeof, the type", "r -> Core.sizeof(r.q)", "Int", "Type{Int}"),
 ("typeassert, the type", "r -> typeassert(1, r.q)", "Int", "Type{Int}"),
 ("Vector{q}", "r -> Vector{r.q}", "Int", "Type{Int}"),
 ("Union{q}", "r -> Union{r.q}", "Int", "Type{Int}"),
 ("Union{q,String}", "r -> Union{r.q,String}", "Int", "Type{Int}"),
 ("Tuple{q}", "r -> Tuple{r.q}", "Int", "Type{Int}"),
 ("a tuple of a type", "r -> typeof((r.q, 1))", "Int", "Type{Int}"),
 ("a tuple of a type, isa", "r -> (r.q, 1) isa Tuple{DataType,Int}", "Int", "Type{Int}"),
 ("Memory{Int}(undef, q)", "r -> length(Core.memorynew(Memory{Int}, r.q))", "3", "Int"),
 ("memoryrefnew, the index", "r -> Core.memoryrefoffset(Core.memoryrefnew(REF, r.q, true))", "2", "Int"),
 ("memoryrefnew, the memory", "r -> Core.memoryrefoffset(Core.memoryrefnew(r.q))", "MEM", "Memory{Int}"),
 ("memoryrefnew, the reference", "r -> Core.memoryrefoffset(Core.memoryrefnew(r.q, 2, true))", "REF", "MemoryRef{Int}"),
 ("memoryrefoffset", "r -> Core.memoryrefoffset(r.q)", "REF", "MemoryRef{Int}"),
 ("memoryrefget, the reference", "r -> Core.memoryrefget(r.q, :not_atomic, true)", "REF", "MemoryRef{Int}"),
 ("memoryrefget, the order", "r -> Core.memoryrefget(REF, r.q, true)", ":not_atomic", "Symbol"),
 ("memoryrefget, the bounds check", "r -> Core.memoryrefget(REF, :not_atomic, r.q)", "true", "Bool"),
 ("memoryrefset!, the order", "r -> Core.memoryrefset!(REF, 7, r.q, true)", ":not_atomic", "Symbol"),
 ("invoke, a method", "r -> invoke(g1, r.q, 1)", "which(g1, (Any,))", "Method"),
 ("invoke, a signature", "r -> invoke(g1, r.q, 1)", "Tuple{Any}", "DataType"),
 ("ccall, the pointer", "r -> ccall(r.q, Csize_t, (Cstring,), \"abc\")", "cglobal(:strlen)", "Ptr{Nothing}"),
 ("a call of it, a function", "r -> r.q(4)", "g1", "typeof(g1)"),
 ("a call of it, a builtin", "r -> r.q(4)", "typeof", "typeof(typeof)"),
 ("a call of it, a closure", "r -> r.q(4)", "Base.Experimental.@opaque((x::Int) -> x + 1)", "C.OpaqueClosure{Tuple{Int},Int}"),
 ("splat, a tuple", "r -> tuple(r.q...)", "(1, 2)", "Tuple{Int,Int}"),
 ("splat, its end", "r -> tuple(IQ()...)", "nothing", "Nothing"),
 ("splat, its end, later", "r -> tuple(IS()...)", "nothing", "Nothing"),
 ("splat, its element", "r -> tuple(IQ()...)", "(1, 2)", "Tuple{Int,Int}"),
 ("for, its end", "r -> (n = 0; for x in IQ(); n += 1; end; n)", "nothing", "Nothing"),
 ("for, its element", "r -> (n = 0; for x in IQ(); n += x; end; n)", "(1, 2)", "Tuple{Int,Int}"),
 ("== nothing", "r -> r.q === nothing", "nothing", "Nothing"),
 ("svec's length", "r -> Core._svec_len(r.q)", "Core.svec(1, 2)", "Core.SimpleVector"),
 ("add_int", "r -> C.Intrinsics.add_int(r.q, 1)", "2", "Int"),
 ("not_int", "r -> C.Intrinsics.not_int(r.q)", "true", "Bool"),
 ("throw's class", "r -> try (r.q ? 1 : 2) catch e; e isa TypeError end", "true", "Bool"),
 ("typeof", "r -> typeof(r.q)", "2", "Int"),
 ("nfields", "r -> nfields(r.q)", "(1, 2)", "Tuple{Int,Int}"),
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
