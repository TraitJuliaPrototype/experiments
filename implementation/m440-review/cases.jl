# m440-review (E-865): directed cases. Each prints lines `name = value | wanted`; singles.jl counts them.
const CASES = Dict{String,String}()
const PRE = "using TraitWorld; @trait Q; @trait Q2; struct HT; x::Int; end; struct MM; x::Int; end; struct Fi{T<:Q}; x::T; end; struct Node{T}; v::Union{Nothing,Fi{T}}; end\n"
# -- a member that the could-join mode excludes: a type that may not be a member itself, under a closed type that joins
CASES["memory"] = """
@show_ :before string(typeof(try Node{Memory{Int}} catch e; e end)) "TypeError"
@implement Q AbstractVector{T} where {T}
@show_ :member Memory{Int} <: Q true
@show_ :control (struct Node2{T}; v::Union{Nothing,Fi{T}}; end; string(fieldtype(Node2{Memory{Int}}, :v))) "Union{Nothing, Fi{Memory{Int64}}}"
@show_ :field string(fieldtype(Node{Memory{Int}}, :v)) "Union{Nothing, Fi{Memory{Int64}}}"
@show_ :value (try Node{Memory{Int}}(Fi{Memory{Int}}(Memory{Int}(undef, 1))).v isa Fi catch e; string(typeof(e)) end) true
"""
CASES["builtin"] = """
@show_ :before string(typeof(try Node{typeof(getfield)} catch e; e end)) "TypeError"
@implement Q Function
@show_ :member typeof(getfield) <: Q true
@show_ :control (struct Node2{T}; v::Union{Nothing,Fi{T}}; end; string(fieldtype(Node2{typeof(getfield)}, :v))) "Union{Nothing, Fi{typeof(getfield)}}"
@show_ :field string(fieldtype(Node{typeof(getfield)}, :v)) "Union{Nothing, Fi{typeof(getfield)}}"
"""
CASES["kinds"] = """
for (n, S) in (("DataType", DataType), ("Module", Module), ("TypeVar", TypeVar), ("Tuple", Tuple{Int}), ("NamedTuple", typeof((a = 1,))), ("Type", Type{Int}), ("closure", typeof(x -> x)), ("Union", Union{HT,MM}), ("MemoryRef", MemoryRef{Int}))
    r = try string(fieldtype(Node{S}, :v)) catch e; string(typeof(e)) end
    println(n, ": ", r)
end
"""
# -- a field with no parameter that names the type being declared
CASES["declself"] = """
@implement Q MM
@show_ :declared (try Core.eval(Main, :(struct A{T}; n::Union{Nothing,A{HT}}; f::Fi{T}; end)); "declared" catch e; string(typeof(e)) end) "TypeError"
if isdefined(Main, :A)
@show_ :applied (try string(fieldtype(A{MM}, :n)) catch e; string(typeof(e)) end) "TypeError"
@show_ :direct (try string(A{HT}) catch e; string(typeof(e)) end) "TypeError"
@show_ :union (try string(Union{Nothing,A{HT}}) catch e; string(typeof(e)) end) "TypeError"
end
"""
# -- the member itself has a field of a type that asks it
CASES["selfmember"] = """
@show_ :plainway (try Core.eval(Main, :(struct S1; kids::Vector{Node{S1}}; end)); "declared" catch e; string(typeof(e)) end) "declared"
@show_ :declared (try Core.eval(Main, :(struct S2 <: Q; kids::Vector{Node{S2}}; end)); "declared" catch e; string(typeof(e)) end) "declared"
@show_ :use (try @eval(@implement Q S2); s = @eval(S2(Node{S2}[Node{S2}(nothing)])); s2 = @eval(S2(Node{S2}[Node{S2}(Fi{S2}(\$s))])); s2.kids[1].v.x === s catch e; sprint(showerror, e) end) true
"""
CASES["implself"] = """
struct R{T}; a::Union{T,Vector{Fi{R{T}}}}; end
r(ex) = try Core.eval(Main, ex); "ok" catch e; e isa LoadError && (e = e.error); first(sprint(showerror, e), 160) end
@show_ :instance r(:(@implement Q R{HT})) "ok"
@show_ :family r(:(@implement Q R{T} where {T})) "ok"
@show_ :value string(typeof(@eval(R{HT}([Fi{R{HT}}(R{HT}(HT(1)))])))) "R{HT}"
struct R2{T} <: Q; a::Union{T,Vector{Fi{R2{T}}}}; end
@show_ :bysuper r(:(@implement Q R2{HT})) "ok"
"""
CASES["implself_end"] = """
struct R{T}; a::Union{T,Vector{Fi{R{T}}}}; end
r(ex) = try Core.eval(Main, ex); "ok" catch e; e isa LoadError && (e = e.error); first(sprint(showerror, e), 160) end
Core.eval(Main, :(const RH = R{T} where {T<:HT}))
@implement Q R{T} where {T}
rh = R{HT}
@show_ :end r(:(delete_membership(Q, R{T} where {T}))) "ok"
@show_ :again r(:(@implement Q \$rh)) "ok"
@show_ :now r(:(R{HT})) "ok"
@show_ :endname r(:(delete_membership(Q, R{HT}))) "ok"
@show_ :gone r(:(delete_membership(Q, R{HT}))) "an error"
"""
# -- a parameter given that exists in its own right, after its membership ended
CASES["given"] = """
@implement Q HT
const F1 = Fi{HT}; const F2 = Union{Nothing,Fi{HT}}; const F3 = Tuple{Int,Fi{HT}}; const F4 = Vector{Fi{HT}}; const F5 = Vector{Union{Nothing,Fi{HT}}}; const F6 = (Pair{S,Fi{HT}} where S); const F7 = Type{Fi{HT}}
struct G{T}; v::Vector{T}; w::Union{Nothing,T}; end
delete_membership(Q, HT)
struct K{T}; f::Fi{T}; v::T; end; struct AK{T}; v::Vector{Vector{T}}; u::Union{Missing,T}; end
app(G, F) = G{F}
@implement Q MM
struct Bd{T,S}; v::Vector{T}; m::Fi{S}; end
b2(F) = Bd{F,MM}
for (n, F) in (("type", F1), ("union", F2), ("tuple", F3), ("vector", F4), ("vector of union", F5), ("unionall", F6), ("Type", F7))
    a = [try string(f(F)) == "" ; "ok" catch e; string(typeof(e)) end for f in (F -> Vector{F}, F -> app(G, F), F -> app(AK, F), b2)]
    @show_ Symbol(replace(n, " " => "_")) join(a, " ") "ok ok ok ok"
end
"""
# -- values and types made while the member was one, used by Base after its membership ended
CASES["after"] = """
@implement Q HT
const n = Node{HT}(Fi{HT}(HT(1))); const vs = [n, n]; const d = Dict(n => 1); const st = Set([n]); const T = Node{HT}; mutable struct Mu{T}; v::Fi{T}; end; const mu = Mu{HT}(Fi{HT}(HT(1))); const rf = Ref(n); const nt = (a = n,); struct BA{T} <: AbstractVector{T}; v::Vector{T}; f::Vector{Node{HT}}; end
struct Wr{T}; w::Node{T}; end; const wr = Wr{HT}(n); show_(x) = sprint(show, x)
delete_membership(Q, HT)
using Serialization, Test
t(name, f) = (r = try f(); "ok" catch e; first(string(typeof(e), ": ", sprint(showerror, e)), 150) end; println(rpad(name, 22), r))
t("show", () -> show_(n)); t("show plain", () -> sprint(show, MIME"text/plain"(), n)); t("show vector", () -> sprint(show, MIME"text/plain"(), vs)); t("show dict", () -> sprint(show, MIME"text/plain"(), d))
t("show type", () -> show_(T)); t("dump", () -> sprint(dump, n)); t("copy", () -> copy(vs)); t("map", () -> map(identity, vs)); t("collect", () -> collect(x for x in vs)); t("broadcast", () -> identity.(vs)); t("filter", () -> filter(x -> true, vs)); t("vcat", () -> vcat(vs, vs)); t("push", () -> push!(copy(vs), n))
t("dict", () -> d[n]); t("dict copy", () -> copy(d)); t("merge", () -> merge(d, d)); t("set union", () -> union(st, st)); t("deepcopy", () -> deepcopy(mu)); t("deepcopy vector", () -> deepcopy(vs)); t("sort", () -> sort(vs; by = x -> 1)); t("similar", () -> similar(vs)); t("zeros", () -> Vector{typeof(n)}(undef, 2)); t("convert", () -> convert(typeof(n), n)); t("typejoin", () -> typejoin(typeof(n), typeof(wr))); t("promote", () -> promote_type(typeof(n), Nothing))
t("literal", () -> [n, nothing]); t("tuple", () -> (n, n)); t("namedtuple", () -> merge(nt, (b = n,))); t("ref", () -> Ref(n)); t("isequal", () -> isequal(n, n)); t("hash", () -> hash(n)); t("MethodError", () -> sprint(showerror, MethodError(sin, (n,)))); t("methods", () -> methods(sin, Tuple{typeof(n)})); t("return_types", () -> Base.return_types(x -> x.v, (typeof(n),))); t("code_typed", () -> code_typed(x -> [x], (typeof(n),))); t("ctor, given T", () -> Wr(n)); t("inferred ctor", () -> (x -> Wr(x))(n)); t("reconstruct", () -> typeof(n)(n.v)); t("wrapper", () -> Node{typeof(n.v.x)}(n.v)); t("sizeof", () -> sizeof(typeof(n))); t("fieldtypes", () -> fieldtypes(typeof(wr)))
t("serialize", () -> (io = IOBuffer(); serialize(io, n); seekstart(io); deserialize(io))); t("task", () -> fetch(@async n)); t("reshape", () -> sum(x -> 1, reshape(vs, 1, 2))); t("view", () -> view(vs, 1:1)[1]); t("accumulate", () -> accumulate((a, b) -> a, vs)); t("hcat", () -> [n n]); t("comprehension", () -> [x for x in vs if true]); t("Test", () -> (@test n == n)); t("setfield", () -> (mu.v = mu.v)); t("BA", () -> BA{HT}([HT(1)], vs))
"""
# the same with a type that has the bound itself (`next` raises there too)
CASES["after_own"] = replace(CASES["after"], "const n = Node{HT}(Fi{HT}(HT(1)))" => "const n = Fi{HT}(HT(1))", "const T = Node{HT}" => "const T = Fi{HT}", "x.v" => "x.x", "f::Vector{Node{HT}}" => "f::Vector{Fi{HT}}", "w::Node{T}" => "w::Fi{T}", "Node{typeof(n.v.x)}(n.v)" => "Fi{typeof(n.x)}(n.x)", "typeof(n)(n.v)" => "typeof(n)(n.x)")
# -- no membership was ever declared: a type with a free variable shows the field's type `Fi{HT}`, and inference meets it
CASES["never"] = """
struct Mx{S,T}; s::S; v::Union{Nothing,Fi{T}}; w::Fi{T}; end
const box = Ref{Any}(1)
fs = Any[x -> x.v, x -> x.w, x -> [x.w], x -> (x.w, x.v), x -> typeof(x.w), x -> Ref(x.v), x -> Some(x.w), x -> (y = x.w; () -> y), x -> [x.v, 1], x -> (a = x.w,), x -> Dict(1 => x.w), x -> x.w isa Fi, x -> convert(Any, x.w), x -> [x.w for _ in 1:2], x -> Base.promote_type(typeof(x.w), Nothing), x -> fieldtype(typeof(x), :w), x -> Core.Typeof(x.w), x -> identity.([x.v]), x -> something(x.v, 1), x -> x.w.x, x -> Vector{typeof(x.w)}(), x -> Union{Nothing,typeof(x.w)}, x -> Vector{Union{Nothing,typeof(x.w)}}(), x -> Type{typeof(x.w)}, x -> (T = typeof(x.w); T => T), x -> ntuple(_ -> x.w, 2), x -> string(x.w), x -> Task(() -> x.w), x -> merge((b = 1,), (a = x.v,)), x -> foldl((a, b) -> b, (x.w, x.v))]
for (i, f) in enumerate(fs), S in (Mx{<:Any,HT}, Mx{Int,<:Any}, Mx)
    r = try string(Base.return_types(f, (S,))[1]) catch e; string("ERROR ", first(sprint(showerror, e), 100)) end
    c = try code_typed(f, (S,)); "" catch e; string("ERROR ", first(sprint(showerror, e), 100)) end
    precompile(f, (S,)); (S === Mx{<:Any,HT} || occursin("ERROR", r * c)) && println(i, " ", S, ": ", r, " ", c)
end
"""
# -- the family of sizes that vanish; a named tuple; a variable tuple
CASES["shapes"] = """
struct Nt{T}; v::NTuple{2,Fi{T}}; end; struct N0{N,T}; v::NTuple{N,Fi{T}}; end; struct Nm{T}; v::@NamedTuple{a::Fi{T}, b::Int}; end; struct Fn{T}; f::Base.RefValue{Fi{T}}; end; struct Ty{T}; f::Type{Fi{T}}; end; struct Wh{T}; f::Vector{<:Fi{T}}; end; struct WhS{T}; f::(Vector{S} where S<:Fi{T}); end; struct Va{T}; f::Tuple{Int,Vararg{Fi{T}}}; end; struct Ch{T}; c::Channel{Fi{T}}; end; struct Di{T}; c::Dict{Int,Fi{T}}; end; struct Ar{T,N}; a::Array{Fi{T},N}; end
q(f) = try string(f()) catch e; string(typeof(e)) end
fs = (() -> Nt{HT}, () -> N0{3,HT}, () -> Nm{HT}, () -> Fn{HT}, () -> Ty{HT}, () -> Wh{HT}, () -> WhS{HT}, () -> Va{HT}, () -> Ch{HT}, () -> Di{HT}, () -> Ar{HT,2}, () -> Ar{HT}, () -> N0{0,HT})
@show_ :none join(map(q, fs), " ") "TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError TypeError"
@implement Q HT
@show_ :member join(map(f -> q(() -> (f(); 1)), fs), "") "1111111111111"
@show_ :fields join(map(f -> q(() -> any(==(Union{}), (T = Base.unwrap_unionall(f()); fieldtypes(T)))), fs), " ") "false false false false false false false false false false false false false"
"""
# -- redeclaring a type in the session
CASES["redeclare"] = """
q(f) = try string(f()) catch e; string(typeof(e)) end
Core.eval(Main, :(struct X1{T}; v::Vector{X1{T}}; f::Fi{T}; end)); o = @eval(X1)
f1() = X1{HT}
@show_ :none q(f1) "TypeError"
Core.eval(Main, :(struct X1{T}; v::Vector{X1{T}}; f::Fi{T}; end))
@show_ :same @eval(X1) === o true
@show_ :again q(() -> Base.invokelatest(f1)) "TypeError"
Core.eval(Main, :(struct X1{T}; v::Vector{X1{T}}; f::Vector{Fi{T}}; end))
@show_ :other q(() -> Base.invokelatest(f1)) "TypeError"
Core.eval(Main, :(struct X1{T}; v::Vector{X1{T}}; f::Vector{T}; end))
@show_ :nofield q(() -> Base.invokelatest(f1)) "X1{HT}"
Core.eval(Main, :(struct X1{T}; v::Vector{X1{T}}; f::Fi{T}; g::Int; end))
@show_ :back q(() -> Base.invokelatest(f1)) "TypeError"
@implement Q HT
@show_ :member q(() -> Base.invokelatest(f1)) "X1{HT}"
"""
# -- state left on the thread: a deep recursion that overflows the stack while fields are made, then a bound that fails
CASES["overflow"] = """
@implement Q Vector{T} where {T}
struct Dp{T}; a::Union{Nothing,Fi{Vector{T}}}; b::Vector{Fi{Vector{T}}}; end
r(T, n) = n == 0 ? Dp{T} : (r(Vector{T}, n - 1); Dp{Tuple{T,n}})
@noinline down(k, T) = (x = Ref(k); y = k % 7 == 0 ? Dp{Tuple{T,Val{k}}} : Int; z = down(k + 1, T); (x[], y, z))
hits = 0
for i in 1:4
    try down(i, Val{(i, :a)}) catch e; e isa StackOverflowError && (global hits += 1) end
    Core.eval(Main, :(struct \$(Symbol(:HX, i)) end)); H = @eval(\$(Symbol(:HX, i)))
    r = try Base.invokelatest(H -> Fi{H}, H); "made" catch e; string(typeof(e)) end
    r == "TypeError" || println("LEFT SET after overflow \$i: ", r)
end
@show_ :overflows hits > 2 true
@show_ :flag (try Fi{HT}; "made" catch e; string(typeof(e)) end) "TypeError"
"""
# -- a finalizer that runs while the fields of a type are made
CASES["expanding"] = """
q(f) = try string(f()) catch e; string(typeof(e)) end
@show_ :declare q(() -> (Core.eval(Main, :(struct W{T}; a::Union{Nothing,W{Vector{T}}}; b::Union{Nothing,Fi{T}}; end)); "ok")) "ok"
@show_ :none q(() -> @eval(W{HT})) "TypeError"
@implement Q HT
@implement Q Vector{T} where {T}
println("one ", @elapsed(q(() -> @eval(W{HT})))); f() = W{Vector{Vector{HT}}}
for i in 1:3; t = @elapsed(r = q(() -> Base.invokelatest(f))); println("  deep ", r, " ", t); end
"""
# -- the declaration of an abstract type of another type's field, and types that use each other through a parameter
CASES["cycle"] = """
q(f) = try string(f()) catch e; string(typeof(e)) end
abstract type AN{X} end
struct Leaf{X,T} <: AN{X}; f::Fi{T}; end
struct Tr{T} <: AN{Leaf{Int,T}}; kids::Vector{Tr{T}}; o::Union{Nothing,AN{Tr{T}}}; end
struct Tr2{T} <: AN{Tr2{T}}; kids::Vector{Leaf{Tr2{T},T}}; end
struct Tr3{T}; m::Dict{T,Tr3{T}}; n::Tuple{Vararg{Tr3{T}}}; end
fs = (() -> Tr{HT}, () -> Tr2{HT}, () -> Vector{Tr{HT}}, () -> AN{Tr2{HT}}, () -> Tr3{Tr2{HT}}, () -> Tr3{HT})
@show_ :none join(map(q, fs), " ") "TypeError TypeError TypeError TypeError TypeError Tr3{HT}"
@implement Q HT
@show_ :member join(map(f -> q(() -> (f(); 1)), fs), "") "111111"
@show_ :kids string(fieldtypes(Tr2{HT})) "(Vector{Leaf{Tr2{HT}, HT}},)"
delete_membership(Q, HT)
@show_ :ended join(map(q, fs), " ") "TypeError TypeError TypeError TypeError TypeError Tr3{HT}"
"""
# -- where a throw is new: code that names such a type and does not make one
CASES["places"] = """
q(f) = try string(f()) catch e; string(typeof(e)) end
struct Ca{K}; items::Dict{K,Vector{Fi{K}}}; end
mk(::Type{T}) where {T} = Ca{T}(Dict())
g(x) = x isa Ca{typeof(x)} ? 1 : 2; h(x::T) where {T} = (c = Ref{Union{Nothing,Node{T}}}(nothing); c[] === nothing)
e(xs::Vector{T}) where {T} = Dict{T,Node{T}}(); k(x::T, n::Union{Nothing,Node{T}} = nothing) where {T} = n === nothing
s(x::T) where {T} = hasfield(Node{T}, :v); z(x) = try g(x) catch; 0 end
println("isa ", q(() -> g(HT(1)))); println("empty ref ", q(() -> h(HT(1)))); println("empty dict ", q(() -> e(HT[]))); println("argument default ", q(() -> k(HT(1)))); println("hasfield ", q(() -> s(HT(1)))); println("typed local ", q(() -> (x = HT(1); y::Union{Nothing,Node{HT}} = nothing; y))); println("annotated method ", q(() -> (@eval(m1(x::Node{HT}) = 1); 1))); println("cache ", q(() -> (mk(HT); 1))); println("free signature ", q(() -> (@eval(m2(x::Node{T}, y::T) where {T<:HT} = 1); 1)))
"""

# -- a family bounded by a set: a membership of the bound makes the family's instance a member (random test, seed 42)
for (n, first) in (("condfamily", ""), ("condfamily2", "@implement Q2 MM"), ("condfamily3", "try D{Vector{HT}} catch; end; try f() catch; end; @implement Q2 MM"))
CASES[n] = """
struct D{T<:Q}; x::Int; end; struct ND{T}; v::Union{Nothing,D{T}}; end
f() = D{Vector{HT}}; fn() = ND{Vector{HT}}; g() = Vector{HT} <: Q; k(x) = x isa Q; h(x::Q) = 1; h(x) = 2; hh(x) = h(x); a() = applicable(m, HT[]); m(x::Q) = 1; ft() = try D{Vector{HT}} catch; 0 end
q(f) = try string(f()) catch e; string(typeof(e)) end
all() = Base.invokelatest(() -> join((q(g), q(() -> k(HT[])), q(() -> hh(HT[])), q(a), q(ft)), " "))
@implement Q Vector{T} where {T<:Q2}
@show_ :none all() "false false 2 false 0"
@show_ :none2 q(f) * " " * q(fn) "TypeError TypeError"
$first
@show_ :none3 q(f) * " " * q(fn) "TypeError TypeError"
@implement Q2 HT
@show_ :fresh (Vector{HT} <: Q) true
@show_ :member all() "true true 1 true D{Vector{HT}}"
@show_ :application q(f) * " " * q(fn) "D{Vector{HT}} ND{Vector{HT}}"
"""
end

# -- an operation of the contract that takes a type which asks for the membership: the methods come before `@implement` (traits 5)
CASES["contract"] = """
@trait Tn begin; put(x::Self, n)::Int; end
struct Fn{T<:Tn}; x::T; end; struct Nn{T}; v::Union{Nothing,Fn{T}}; end
r(ex) = try Core.eval(Main, ex); "ok" catch e; while e isa LoadError; e = e.error; end; first(sprint(showerror, e), 160) end
struct A1; end; struct A2; end; struct A3 <: Tn; end; struct A4; end; struct A5 <: Tn; end
@show_ :before_field r(:(put(x::A1, n::Union{Any,Nn{A1}})::Int = 1; put(x::A1, n::Nn{A1})::Int = 2; put(x::A1, n)::Int = 1; @implement Tn A1)) "ok"
@show_ :before_own r(:(put(x::A4, n::Fn{A4})::Int = 2; put(x::A4, n)::Int = 1; @implement Tn A4)) "ok"
@show_ :block_field r(:(@implement Tn A2 begin; put(x::A2, n) = 1; put(x::A2, n::Nn{A2}) = 2; end)) "ok"
@show_ :declared_super r(:(put(x::A3, n::Nn{A3})::Int = 2; put(x::A3, n)::Int = 1; @implement Tn A3)) "ok"
@show_ :result r(:(mk5(x::A5)::Nn{A5} = Nn{A5}(nothing); mk5(A5()))) "ok"
"""
