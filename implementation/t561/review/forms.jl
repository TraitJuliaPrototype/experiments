# (c, d, e) Forms the stage's programs do not have: old code, code compiled after the membership, and the same code at a field that names no set.   forms.jl <row>
using TraitWorld
@trait Q; @trait R; abstract type Ad end; struct A; v::Int; end; struct B <: Ad; v::Float64; end; struct Bx{T}; v::T; end
@implement Q A
mutable struct H; q::Q; v::Vector{Q}; t::Tuple{Q,Int}; u::Union{Q,Nothing}; H(q) = (h = new(); h.q = A(0); h.v = Q[]; h.t = (A(0), 1); h.u = nothing; h); end
mutable struct F; q; v; t; u; end
mutable struct HT; q::Type{<:Q}; end; mutable struct Sq; x::Q; end; mutable struct Sb; x::Bool; @atomic y::Q; end
@noinline va(xs...) = xs; @noinline va1(a, xs...) = (xs, length(xs)); vi(xs...) = xs[1]; @noinline kw(; k...) = values(k)[1]; @noinline sva(xs::Vararg{Any,2}) = xs isa Tuple{Q,Any}
@generated gva(xs...) = :(xs[1] isa Type ? 1 : 2); Base.@constprop :aggressive @noinline cva(c, xs...) = c ? xs[1] : nothing
@noinline id(@nospecialize(x)) = x; @noinline tq(x::Tuple{Q,Int}) = 1; @noinline tq(x) = 0; @noinline tt(x::Tuple{Type,Int}) = 1; @noinline tt(x) = 0; @noinline dt(x::Tuple{DataType,Int}) = 1; @noinline dt(x) = 0
@noinline thr(x) = throw(x); bang!(r) = (r[] += 1; r[])
# name, code of a holder r, the membership, the new member's value
const ROWS = vcat(
  # (c) a type object joins Q
  [("$n, by $m", c, "@implement Q $m", v) for (m, v) in ("Type{Int}" => "Int", "Type{Bx{T}} where {T}" => "Bx{Int}", "Type{Vector}" => "Vector", "Type{Union{Int,String}}" => "Union{Int,String}") for (n, c) in (
     "a tuple" => "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "a tuple's kind" => "r -> (t = (r.q, 1); t isa Tuple{DataType,Int})", "a tuple, dispatched" => "r -> (t = (r.q, 1); (tq(t), tt(t), dt(t)))", "a tuple's element" => "r -> (t = (r.q, 1); t[1] isa Type)",
     "a vararg" => "r -> va(r.q, 1)[1] isa Type", "a vararg inlined" => "r -> vi(r.q, 1) isa Type", "a vararg after one" => "r -> va1(1, r.q, 2)[1] isa Tuple{Type,Int}", "a vararg const" => "r -> cva(true, r.q, 3) isa Type", "a generated vararg" => "r -> gva(r.q, 1)",
     "a loop" => "r -> (z = 0; for y in (r.q, 1); y isa Type && (z += 1); end; z)", "keywords" => "r -> kw(k = r.q) isa Type", "a named tuple" => "r -> ((a = r.q,).a isa Type, (a = r.q,) isa NamedTuple{(:a,),Tuple{DataType}})", "a closure's vararg" => "r -> (f = (ys...) -> ys; f(r.q, 2) isa Tuple{Type,Int})",
     "a splat of a tuple" => "r -> va((r.q, 1)...) isa Tuple{Type,Int}", "typeof a tuple" => "r -> typeof((r.q,)) === Tuple{DataType}", "map of a tuple" => "r -> map(y -> y isa Type, (r.q, 1))", "svec" => "r -> Core.svec(r.q)[1] isa Type", "a sparam vararg" => "r -> sva(r.q, 1)")], [
  # (c) sets of type objects, by a set
  ("a tuple, through a set", "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "@implement Q R; @implement R Type{Int}", "Int"),
  ("a tuple, DataType joins", "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "@implement Q DataType", "Int"),
  ("a tuple, Type of a set's members", "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "@implement R Int; @implement Q Type{T} where {T<:R}", "Int"),
  ("a tuple, Type joins", "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "@implement Q Type", "Int"),
  ("a tuple, of a type above", "r -> (t = (r.q, 1); t isa Tuple{Type,Int})", "@implement Q Type{T} where {T<:Integer}", "Int"),
  # (d) other questions
  ("intrinsic add", "r -> Core.Intrinsics.add_int(r.q, 1)", "@implement Q Int", "1"), ("intrinsic not", "r -> Core.Intrinsics.not_int(r.q)", "@implement Q Bool", "true"),
  ("bitcast", "r -> Core.Intrinsics.bitcast(UInt64, r.q)", "@implement Q Int", "1"), ("bitcast to", "r -> Core.Intrinsics.bitcast(id(UInt64), r.q)", "@implement Q Int", "1"),
  ("swapfield", "r -> (s = Sb(false, A(1)); Core.swapfield!(s, :x, r.q); s.x)", "@implement Q Bool", "true"), ("replacefield", "r -> (s = Sb(false, A(1)); Core.replacefield!(s, :x, false, r.q); s.x)", "@implement Q Bool", "true"),
  ("replacefield, expected", "r -> (s = Sb(true, A(1)); Core.replacefield!(s, :x, r.q, false)[2])", "@implement Q Bool", "true"), ("modifyfield", "r -> (s = Sb(false, A(1)); Core.modifyfield!(s, :x, |, r.q); s.x)", "@implement Q Bool", "true"),
  ("modifyfield, op", "r -> (s = Sb(false, A(1)); Core.modifyfield!(s, :x, (a, b) -> b, r.q); s.x)", "@implement Q Bool", "true"), ("setfieldonce", "r -> Core.setfieldonce!(Ref{Bool}(), :x, r.q)", "@implement Q Bool", "true"),
  ("memoryrefswap", "r -> (m = Memory{Bool}(undef, 1); m[1] = false; Core.memoryrefswap!(memoryref(m), r.q, :not_atomic, true); m[1])", "@implement Q Bool", "true"),
  ("memoryrefreplace", "r -> (m = Memory{Bool}(undef, 1); m[1] = true; Core.memoryrefreplace!(memoryref(m), r.q, false, :not_atomic, :not_atomic, true)[2])", "@implement Q Bool", "true"),
  ("throw, catch", "r -> try; throw(r.q); catch e; e isa ErrorException; end", "@implement Q ErrorException", "ErrorException(\"a\")"), ("throw in a callee", "r -> try; thr(r.q); catch e; e isa BoundsError ? 1 : 2; end", "@implement Q BoundsError", "BoundsError()"),
  ("typeof ===", "r -> typeof(r.q) === B", "@implement Q B", "B(1.0)"), ("typeof === in a branch", "r -> typeof(r.q) === B ? 1 : 2", "@implement Q B", "B(1.0)"), ("typeof <:", "r -> typeof(r.q) <: Ad", "@implement Q B", "B(1.0)"), ("typeof, >:", "r -> Union{B,Int} >: typeof(r.q)", "@implement Q B", "B(1.0)"),
  ("fieldtype of typeof", "r -> fieldtype(typeof(r.q), 1)", "@implement Q B", "B(1.0)"), ("parameter", "r -> (Bx{typeof(r.q)} === Bx{B})", "@implement Q B", "B(1.0)"), ("a box's type", "r -> Bx(r.q) isa Bx{B}", "@implement Q B", "B(1.0)"), ("a vector of it", "r -> [r.q] isa Vector{B}", "@implement Q B", "B(1.0)"),
  ("a union apart", "r -> (y = r.u; y === nothing ? 0 : y isa Ad ? 1 : 2)", "@implement Q B", "B(1.0)"), ("isa an abstract", "r -> r.q isa Ad", "@implement Q B", "B(1.0)"), ("not isa, then", "r -> (y = r.q; !(y isa A) ? (y isa B) : false)", "@implement Q B", "B(1.0)"),
  ("a global function", "r -> r.q(2)", "@implement Q typeof(sin)", "sin"), ("a callable", "r -> (r.q isa Function, r.q isa Core.Callable)", "@implement Q typeof(sin)", "sin"), ("applied", "r -> Core._apply_iterate(iterate, tuple, r.q)", "@implement Q Tuple{Int}", "(1,)"),
  ("a pointer's load", "r -> (x = Ref(3); GC.@preserve x unsafe_load(Ptr{Int}(pointer_from_objref(x)), r.q))", "@implement Q Int", "1"), ("ccall's argument", "r -> ccall(:abs, Cint, (Cint,), r.q)", "@implement Q Int32", "Int32(-2)"),
  ("a phi", "r -> (y = rand() < 2 ? r.q : 1; y === 1)", "@implement Q Int", "1"), ("a phi's branch", "r -> (y = rand() < 2 ? r.q : nothing; y isa Int ? y + 1 : 0)", "@implement Q Int", "1"), ("a loop's variable", "r -> (y = r.q; for i in 1:2; y isa Int && (y += 1); end; y)", "@implement Q Int", "1"),
  ("sizeof its type", "r -> Core.sizeof(typeof(r.q))", "@implement Q Int16", "Int16(1)"), ("nfields", "r -> nfields(r.q)", "@implement Q Tuple{Int,Int}", "(1, 2)"), ("isdefined", "r -> isdefined(r.q, 2)", "@implement Q Tuple{Int,Int}", "(1, 2)"), ("isdefined by name", "r -> isdefined(r.q, :num)", "@implement Q Rational{Int}", "1//2"),
  ("getfield by number", "r -> getfield(r.q, 2)", "@implement Q Tuple{Int,Int}", "(1, 2)"), ("a tuple of it", "r -> r.t isa Tuple{B,Int}", "@implement Q B", "B(1.0)"), ("a tuple's first", "r -> r.t[1] isa B ? r.t[1].v : 0", "@implement Q B", "B(1.0)"),
  ("hash", "r -> objectid(r.q) === objectid(1)", "@implement Q Int", "1"), ("a mutable's store", "r -> (s = Sb(false, A(1)); s.x = r.q; s.x)", "@implement Q Bool", "true"), ("a struct made", "r -> Sb(r.q, A(1)).x", "@implement Q Bool", "true"), ("an array's index", "r -> [4, 5][r.q]", "@implement Q Int", "2"),
  ("a range's end", "r -> sum(1:r.q)", "@implement Q Int", "3"), ("a string of it", "r -> string(r.q)", "@implement Q Int", "3"), ("a condition kept", "r -> (c = r.q isa Bool; y = r.q; c ? (y ? 1 : 2) : 3)", "@implement Q Bool", "true"), ("&&, ||", "r -> (r.q && true) || false", "@implement Q Bool", "true"),
  ("an opaque closure", "r -> (Base.Experimental.@opaque (x::Bool) -> x)(r.q)", "@implement Q Bool", "true"), ("an opaque closure's result", "r -> (x = r.q; (Base.Experimental.@opaque () -> x)() isa Bool)", "@implement Q Bool", "true"), ("a finalizer", "r -> (finalizer(r.q, Ref(1)); 1)", "@implement Q typeof(identity)", "identity"),
  ("invokelatest", "r -> Base.invokelatest(r.q, 1)", "@implement Q typeof(identity)", "identity"), ("a scope", "r -> Core.Typeof(r.q) === Type{Int}", "@implement Q Type{Int}", "Int"), ("a type value applied", "r -> Vector{r.q} === Vector{Int}", "@implement Q Type{Int}", "Int"), ("a union of it", "r -> Union{r.q, Nothing} === Union{Int,Nothing}", "@implement Q Type{Int}", "Int"),
  ("isa a type value of it", "r -> 1 isa r.q", "@implement Q Type{Int}", "Int"), ("<: a type value of it", "r -> Int <: r.q", "@implement Q Type{Int}", "Int"), ("new of it", "r -> r.q(2.0)", "@implement Q Type{Int}", "Int"), ("a typevar", "r -> TypeVar(:T, r.q).ub", "@implement Q Type{Int}", "Int"), ("a type's field", "r -> r.q.name.name", "@implement Q Type{Int}", "Int"),
  ("a map over it", "r -> map(y -> y isa Bool, r.v)", "@implement Q Bool", "true"), ("a comprehension", "r -> [y isa Bool ? 1 : 0 for y in r.v]", "@implement Q Bool", "true"), ("any", "r -> any(identity, r.v)", "@implement Q Bool", "true"), ("findfirst", "r -> findfirst(r.v)", "@implement Q Bool", "true"), ("a sum", "r -> sum(r.v)", "@implement Q Int", "2"),
  ("a dict's key", "r -> get(Dict{Any,Int}(1 => 7), r.q, 0)", "@implement Q Int", "1"), ("== ", "r -> r.q == 1", "@implement Q Int", "1"), ("=== a constant", "r -> r.q === :a", "@implement Q Symbol", ":a"), ("=== nothing", "r -> r.q === nothing", "@implement Q Nothing", "nothing"), ("a switch", "r -> r.q === 1 ? :a : r.q === 2 ? :b : :c", "@implement Q Int", "2"),
])
ARGS[1] == "count" && (println(length(ROWS)); exit())
name, code, decl, val = ROWS[parse(Int, ARGS[1])]
hold(T, x) = T === F ? F(x, Any[x], (x, 1), x) : (h = H(x); h.q = x; h.v = Q[x]; (try; h.t = (x, 1); catch; end); h.u = x; h)
ask(f, a) = try Base.invokelatest(f, a) catch e; nameof(typeof(e)) end
old = eval(Meta.parse(code)); ts = Base.code_typed(old, (H,))[1][2]; ask(old, H(A(1)))
print(rpad(name, 46), "inferred ", rpad(first(string(ts), 26), 28)); flush(stdout)
joined = try eval(Meta.parse("begin $decl end")); x = eval(Meta.parse(val)); Base.invokelatest(isa, x, Q) catch e; false end
if !joined; println("not asked: the library refuses the membership"); exit(); end
x = eval(Meta.parse(val)); same(a, b) = isequal(a, b) || string(a) == string(b)
w = ask(eval(Meta.parse(code)), F(x, Any[x], (x, 1), x)); print("wanted ", first(string(w), 40)); flush(stdout)
h = Base.invokelatest(hold, H, x); fr = ask(eval(Meta.parse(code)), h); print("  fresh ", first(string(fr), 40)); flush(stdout)
o = ask(old, h); println("  old ", first(string(o), 40), same(o, w) && same(fr, w) ? "" : "  WRONG")
