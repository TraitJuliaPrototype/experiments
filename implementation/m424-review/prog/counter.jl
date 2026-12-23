# m424-review (E-824): what the counter of `evaluate_total` sees. Each question is hidden from inference and run twice by
# `Core._call_in_world_total`, before and after the membership; a row whose answer changes and whose second run counts
# nothing is one a fold would keep for good.      counter.jl
using TraitWorld
@trait Q
@trait P
struct HU end; @implement Q HU; @implement P HU
asked() = ccall(:jl_membership_asked, Csize_t, ())
struct Foo{T<:Q} end; struct Fc{A,B<:A} end
mutable struct Mq; v::Q; end
struct Sq; v::Q; end
kk(x) = 1; kk(x::Q) = 2
ap(x::Q) = 1
struct FB{T}; v::Union{Nothing,Foo{T}}; end
Base.convert(::Type{Mq}, x::Q) = Mq(HU())
const VQ = Q[HU()]; const MQ = Mq(HU()); const DC = Dict{Any,Any}()
global GQ::Q = HU()
gen(x) = _gen(x); @generated _gen(x) = x <: Q ? 2 : 1
rt(x) = 1; rt(x::Q) = 2.0
kwf(x; k::Any = 1) = x isa Q
const QS = Pair{String,Any}[
    "isa" => (@nospecialize(H), @nospecialize(x)) -> x isa Q,
    "isa Vector{<:Q}" => (@nospecialize(H), @nospecialize(x)) -> [x] isa Vector{<:Q},
    "isa Tuple{Q,Int}" => (@nospecialize(H), @nospecialize(x)) -> (x, 1) isa Tuple{Q,Int},
    "isa Type{<:Q}" => (@nospecialize(H), @nospecialize(x)) -> H isa Type{<:Q},
    "isa Union{Q,Int}" => (@nospecialize(H), @nospecialize(x)) -> x isa Union{Q,Int},
    "typeassert" => (@nospecialize(H), @nospecialize(x)) -> (x::Q; 1),
    "<:" => (@nospecialize(H), @nospecialize(x)) -> H <: Q,
    "<: nested" => (@nospecialize(H), @nospecialize(x)) -> Tuple{Vector{H},Int} <: Tuple{Vector{<:Q},Any},
    ">: where" => (@nospecialize(H), @nospecialize(x)) -> (Vector{T} where T<:Q) >: Vector{H},
    "== of types" => (@nospecialize(H), @nospecialize(x)) -> (Union{H,Q} == Q),
    "typeintersect" => (@nospecialize(H), @nospecialize(x)) -> string(typeintersect(H, Q)),
    "typeintersect Vector" => (@nospecialize(H), @nospecialize(x)) -> string(typeintersect(Vector{H}, Vector{<:Q})),
    "typeintersect sets" => (@nospecialize(H), @nospecialize(x)) -> string(typeintersect(Tuple{Q,H}, Tuple{H,Q})),
    "typejoin" => (@nospecialize(H), @nospecialize(x)) -> string(typejoin(H, HU)),
    "promote_typejoin" => (@nospecialize(H), @nospecialize(x)) -> string(Base.promote_typejoin(H, HU)),
    "typesubtract" => (@nospecialize(H), @nospecialize(x)) -> string(Core.Compiler.typesubtract(Union{H,Int}, Q, 3)),
    "hasintersect" => (@nospecialize(H), @nospecialize(x)) -> Core.Compiler.hasintersect(H, Q),
    "has_empty_intersection" => (@nospecialize(H), @nospecialize(x)) -> ccall(:jl_has_empty_intersection, Cint, (Any, Any), Vector{H}, Vector{<:Q}),
    "tuple of sets" => (@nospecialize(H), @nospecialize(x)) -> string(Tuple{H,Q}),
    "apply" => (@nospecialize(H), @nospecialize(x)) -> (Foo{H}; 1),
    "apply by param" => (@nospecialize(H), @nospecialize(x)) -> (Fc{Q,H}; 1),
    "apply nested" => (@nospecialize(H), @nospecialize(x)) -> (Vector{Foo{H}}; 1),
    "apply where" => (@nospecialize(H), @nospecialize(x)) -> (Dict{Int,T} where T<:Foo{H}; 1),
    "store Vector{Q}" => (@nospecialize(H), @nospecialize(x)) -> (VQ[1] = x; VQ[1] = HU(); 1),
    "push! Vector{Q}" => (@nospecialize(H), @nospecialize(x)) -> (push!(VQ, x); pop!(VQ); 1),
    "setfield!" => (@nospecialize(H), @nospecialize(x)) -> (MQ.v = x; MQ.v = HU(); 1),
    "swapfield!" => (@nospecialize(H), @nospecialize(x)) -> (@atomicswap(Mq(HU()).v = x) ; 1),
    "new" => (@nospecialize(H), @nospecialize(x)) -> (Sq(x); 1),
    "splatnew" => (@nospecialize(H), @nospecialize(x)) -> (Core._apply_iterate(iterate, Sq, (x,)); 1),
    "global store" => (@nospecialize(H), @nospecialize(x)) -> (setglobal!(Main, :GQ, x); 1),
    "invoke by signature" => (@nospecialize(H), @nospecialize(x)) -> invoke(ap, Tuple{Q}, x),
    "field type" => (@nospecialize(H), @nospecialize(x)) -> string(fieldtype(FB{H}, 1)),
    "dispatch" => (@nospecialize(H), @nospecialize(x)) -> kk(x),
    "dispatch, a type" => (@nospecialize(H), @nospecialize(x)) -> Base.inferencebarrier(kk)(x),
    "MethodError" => (@nospecialize(H), @nospecialize(x)) -> ap(x),
    "applicable" => (@nospecialize(H), @nospecialize(x)) -> applicable(ap, x),
    "hasmethod" => (@nospecialize(H), @nospecialize(x)) -> hasmethod(ap, Tuple{H}),
    "which" => (@nospecialize(H), @nospecialize(x)) -> string(which(kk, Tuple{H}).sig),
    "methods" => (@nospecialize(H), @nospecialize(x)) -> length(methods(kk, Tuple{H})),
    "convert" => (@nospecialize(H), @nospecialize(x)) -> (convert(Mq, x); 1),
    "return type" => (@nospecialize(H), @nospecialize(x)) -> string(Base.promote_op(rt, H)),
    "return_types" => (@nospecialize(H), @nospecialize(x)) -> string(Base.return_types(rt, Tuple{H})),
    "infer_effects" => (@nospecialize(H), @nospecialize(x)) -> Base.is_nothrow(Base.infer_effects(ap, Tuple{H})),
    "generated" => (@nospecialize(H), @nospecialize(x)) -> gen(x),
    "invokelatest" => (@nospecialize(H), @nospecialize(x)) -> Base.invokelatest(kk, x),
    "keyword" => (@nospecialize(H), @nospecialize(x)) -> kwf(x; k = x),
    "typeassert, stored" => (@nospecialize(H), @nospecialize(x)) -> (Core.memoryrefset!(Core.memoryref(VQ.ref), x, :not_atomic, false); 1),
    "setfield! builtin" => (@nospecialize(H), @nospecialize(x)) -> (setfield!(MQ, :v, x); 1),
    "new, by eval" => (@nospecialize(H), @nospecialize(x)) -> (ccall(:jl_new_structv, Any, (Any, Ptr{Any}, UInt32), Sq, Any[x], 1); 1),
    "finalizer" => (@nospecialize(H), @nospecialize(x)) -> (finalizer(y -> y.v isa Q, Mq(HU())); GC.gc(); 1),
    "interpreted" => (@nospecialize(H), @nospecialize(x)) -> Core.eval(Main, :(let y = $x; y isa Q end)),
    "catch" => (@nospecialize(H), @nospecialize(x)) -> try; x::Q; 1; catch; 0; end,
    "reduce" => (@nospecialize(H), @nospecialize(x)) -> string(eltype(Base.map(identity, Any[x, HU()]))),
    "eltype broadcast" => (@nospecialize(H), @nospecialize(x)) -> string(eltype(((y -> y).(Any[x, HU()])))),
    "All{Q,P}" => (@nospecialize(H), @nospecialize(x)) -> x isa TraitWorld.All{Tuple{Q,P}},
]
run2(f, H, x) = (v = nothing; n = (0, 0); for i in 1:2
    a = asked(); v = try Core._call_in_world_total(Base.get_world_counter(), Base.inferencebarrier(f), H, x) catch e; nameof(typeof(e)) end
    n = (n[2], Int(asked() - a)); end; (v, n))
for (n, f) in QS
    T = gensym(:H); H = Core.eval(Main, :(struct $T end; $T)); x = Base.invokelatest(H)
    Core.eval(Main, :(@implement P $H)); fs(z) = replace(string(z), string(T) => "H")
    a, na = Base.invokelatest(run2, f, H, x); Core.eval(Main, :(@implement Q $H))
    b, nb = Base.invokelatest(run2, f, H, x)
    s = fs(a) != fs(b) ? (na[2] == 0 || nb[2] == 0 ? "  KEPT" : "  seen") : "  same"
    println(rpad(n, 24), rpad(fs(a), 34), na, "   ", rpad(fs(b), 34), nb, s); flush(stdout)
end
