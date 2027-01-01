# The probes of the instances (README, "The instances"): each row is a process of its own, since a fault here is a hang.
#     julia --project=<TraitWorld> instances.jl            lists the rows
#     julia --project=<TraitWorld> instances.jl <row>      runs one
using TraitWorld
@trait X begin; nm(x::X)::Int; end
@trait Y <: X begin; end
@trait Z begin; end
struct S end;       nm(::S) = 1;  @implement X S; @implement Z S      # joins by @implement alone
struct S2 end;      nm(::S2) = 4; @implement X S2
struct D <: X end;  nm(::D) = 2;  @implement X D                      # by its definition
struct E <: X end;  nm(::E) = 3;  @implement X E
struct F <: Y end;  nm(::F) = 5;  @implement X F; @implement Y F      # by its definition, in a trait under X
struct P{T}; x::T; end
const Row = Pair{String,Any}
const U = Union{X,S}
function hints()
    Core.eval(Main, quote
        struct ErrS <: Exception end; struct ErrD <: X end
        nm(::ErrS) = 1; nm(::ErrD) = 1; @implement X ErrS; @implement X ErrD
        Base.Experimental.register_error_hint((io, ex) -> print(io, "HINT"), X)
    end)
    @invokelatest (() -> map(e -> sprint(Base.Experimental.show_error_hints, e), (Main.ErrS(), Main.ErrD())))()
end
const rows = Row[
  # the joins
  "typejoin(S, D)"            => () -> typejoin(S, D),
  "typejoin(D, S)"            => () -> typejoin(D, S),
  "typejoin(S, S2)"           => () -> typejoin(S, S2),
  "typejoin(D, E)"            => () -> typejoin(D, E),
  "typejoin(S, X)"            => () -> (typejoin(S, X), typejoin(X, S)),
  "typejoin(F, D), Y <: X"    => () -> typejoin(F, D),
  "typejoin(D, F), Y <: X"    => () -> typejoin(D, F),
  "typejoin(All{X,Z}, D)"     => () -> typejoin(All{X,Z}, D),
  "typejoin(D, All{X,Z})"     => () -> typejoin(D, All{X,Z}),
  "typejoin(Dynamic{X}, D)"   => () -> typejoin(Dynamic{X}, D),
  "typejoin(P{S}, P{D})"      => () -> typejoin(P{S}, P{D}),
  "typejoin(P{U}, P{X})"      => () -> (J = typejoin(P{U}, P{X}); (J, P{U} <: J, P{X} <: J)),
  "typejoin(Tuple{S}, Tuple{D})" => () -> typejoin(Tuple{S,Int}, Tuple{D,Int}),
  "promote_typejoin(S, D)"    => () -> Base.promote_typejoin(S, D),
  "promote_typejoin_union"    => () -> Base.promote_typejoin_union(Union{S,D}),
  "eltype(Tuple{S,D})"        => () -> eltype(Tuple{S,D}),
  # what a user writes
  "[S(), D()]"                => () -> typeof([S(), D()]),
  "[D(), S()]"                => () -> typeof([D(), S()]),
  "[D(), E()]"                => () -> typeof([D(), E()]),
  "[D(), E(), S()]"           => () -> typeof([D(), E(), S()]),
  "map(identity, Any[...])"   => () -> typeof(map(identity, Any[S(), D()])),
  "collect of a generator"    => () -> typeof(collect(x for x in Any[S(), D()])),
  "a comprehension"           => () -> typeof([x for x in Any[S(), D()]]),
  "... D, E, then S"          => () -> typeof([x for x in Any[D(), E(), S()]]),
  "a broadcast"               => () -> typeof(identity.(Any[S(), D()])),
  "Dict(a => S(), b => D())"  => () -> typeof(Dict("a" => S(), "b" => D())),
  "vcat"                      => () -> (typeof(vcat([S()], [D()])), typeof([[S()]; [D()]])),
  "unique, Set"               => () -> (typeof(unique(Any[S(), D()])), typeof(Set([S(), D()]))),
  "keywords"                  => () -> ((; kw...) -> typeof(values(kw)))(a = S(), b = D()),
  "a ternary, inferred"       => () -> Base.infer_return_type(c -> c ? S() : D(), (Bool,)),
  "a literal, inferred"       => () -> Base.infer_return_type(() -> [S(), D()], ()),
  # inference's join: it ends, and holds what goes in
  "a join of five, inferred"  => () -> Base.infer_return_type((c, a) -> c == 1 ? S() : c == 2 ? D() : c == 3 ? E() : c == 4 ? S2() : a, (Int, X)),
  "a loop, inferred"          => () -> Base.infer_return_type((n, a) -> (x = a; for i in 1:n; x = x isa S ? D() : x isa D ? P(x) : x isa P ? E() : S(); end; x), (Int, F)),
  "a growing loop, inferred"  => () -> Base.infer_return_type(n -> (x = S(); for i in 1:n; x = i == 3 ? D() : P(x); end; x), (Int,)),
  # equality
  "U == X, hash"              => () -> (U == X, hash(U) == hash(X), isequal(U, X)),
  "Tuple{U} == Tuple{X}"      => () -> (Tuple{U} == Tuple{X}, hash(Tuple{U}) == hash(Tuple{X}), get(Dict{Any,Int}(Tuple{X} => 1), Tuple{U}, 0)),
  "Union{X,D} == X"           => () -> (Union{X,D} == X, P{U} == P{X}),
  "a field's type redeclared" => () -> (Core.eval(Main, :(struct Q; x::Union{X,S}; end)); a = fieldtype(@invokelatest(getglobal(Main, :Q)), 1); Core.eval(Main, :(struct Q; x::X; end)); (a, fieldtype(@invokelatest(getglobal(Main, :Q)), 1))),
  # the tree shown
  "supertypes(S), (D)"        => () -> (InteractiveUtils.supertypes(S), InteractiveUtils.supertypes(D)),
  "subtypes(X)"               => () -> InteractiveUtils.subtypes(X),
  "Base.show_supertypes"      => () -> sprint(Base.show_supertypes, S),
  "types printed"             => () -> string(Vector{S}, " ", U, " ", Union{S,D}, " ", P{<:X}, " ", typeof([D(), E()])),
  "methodswith"               => () -> (length(InteractiveUtils.methodswith(S, nm)), length(InteractiveUtils.methodswith(S, nm; supertypes = true))),
  "an error's hint at a trait" => () -> hints(),
]
# what a user meets: a vector of the trait and a member by `@implement`
xs = X[D(), E()]; hv(v::Vector{<:X}) = "Vector{<:X}"; hv(v) = "other"
append!(rows, Any[
    "u: [S(), S2()]" => () -> typeof([S(), S2()]),
    "u: [F(), D()], Y <: X" => () -> typeof([F(), D()]),
    "u: h(::Vector{<:X}) at [D(), S()]" => () -> (hv([D(), E()]), hv([D(), S()])),
    "u: vcat(X[D(), E()], [S()])" => () -> typeof(vcat(xs, [S()])),
    "u: vcat(xs, [S()], [D()])" => () -> typeof(vcat(xs, [S()], [D()])),
    "u: vcat([S()], [D()], xs)" => () -> typeof(vcat([S()], [D()], xs)),
    "u: [xs; S()]" => () -> typeof([xs; S()]),
    "u: push!, append! to X[...]" => () -> (typeof(push!(copy(xs), S())), typeof(append!(copy(xs), [S()]))),
    "u: [x for x in Any[D, E, S]]" => () -> typeof([x for x in Any[D(), E(), S()]]),
    "u: [x for x in Any[S, D, E]]" => () -> typeof([x for x in Any[S(), D(), E()]]),
    "u: map(identity, X[S, D])" => () -> typeof(map(identity, X[S(), D()])),
    "u: map(identity, X[D, S])" => () -> typeof(map(identity, X[D(), S()])),
    "u: identity.(X[S, D])" => () -> typeof(identity.(X[S(), D()])),
    "u: replace(xs, D() => S())" => () -> typeof(replace(xs, D() => S())),
    "u: union(xs, [S()])" => () -> typeof(union(xs, [S()])),
    "u: merge of Dict{Int,X}, {Int,S}" => () -> typeof(merge(Dict{Int,X}(1 => D()), Dict(2 => S()))),
    "u: get(::Dict{Int,X}, 1, S())" => () -> Base.infer_return_type(d -> get(d, 1, S()), (Dict{Int,X},)),
    "u: map over Vector{X}, inferred" => () -> (Base.infer_return_type(v -> map(identity, v), (Vector{X},)), Base.infer_return_type(v -> [x for x in v], (Vector{X},))),
    "u: X[x for x in xs], collect(X, xs)" => () -> (typeof(X[x for x in X[S(), D()]]), typeof(collect(X, X[S(), D()])), typeof(map!(identity, similar(xs), X[S(), D()]))),
    "u: promote_type(X, S)" => () -> promote_type(X, S),
])
using InteractiveUtils
if isempty(ARGS)
    foreach(r -> println(first(r)), rows)
else
    r = only(filter(r -> first(r) == ARGS[1], rows))
    v = try; repr(Base.invokelatest(last(r))); catch e; "RAISES " * first(sprint(showerror, e), 300); end
    println(rpad(ARGS[1], 30), " => ", v)
end
