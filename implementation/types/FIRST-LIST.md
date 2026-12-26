# The first list: weak places found before reading ours (review `types`, E-1014)

Written after reading the references (`traits.md` whole, `facts.md` §1 to §3, `compiler.md` §4 and §7, `proofs.md`), the
plan of the fully typed packages, the bounds check's design and the findings list §3 without 1118, 1148, 1149. Not yet
opened: `open-issues.md` §2, `goals.md` §3, those three findings, the reviews, `uni/README.md`, the session notes.
The brief names the subject of part A and a list of places to look; both were known to me. What is below is what I
found there with probes of my own. Build: Julia `wt/memr-juliab` b0e918e1c4, TraitWorld `unified` 6abfa9a. Plain Julia:
`julia-vanilla` (v1.13.2). Each item: the rule, the probe, what ran. Logs: `logs/<probe>.log`.

Ordered by how much rests on the place, as I see it now.

1. **A variable stands for any type; the check reads it at one type that values have.**
   - The rule: a method of a fully typed package is checked once, each `where` variable at an opaque concrete type
     (traits §14.1). Julia binds a variable in an invariant place to whatever type stands there: a union, a trait, an
     abstract type, `Union{}`.
   - The entrances found: `Vector{T}`; `Type{T}`; a struct's parameter (`Pair2{F}`); a trait's parameter
     (`Iterable{T}`, the element type); a variable that the diagonal rule would make concrete and that also stands in
     an invariant place (`add3(x::T, y::T, v::Vector{T})`).
   - Ran (`p21_union_composes`): `Meters` and `Seconds` are members of Base's `Additive` with no `+` between them.
     `Union{Meters,Seconds} <: Additive` is true. `add2(v::Vector{T})::T where {T<:Additive} = v[1] + v[2]` passes its
     package's check. A second fully typed package that calls it at `Vector{Union{Meters,Seconds}}` passes. A program
     that calls that passes `fully_typed`. The run raises `MethodError: +(::Meters, ::Seconds)` inside `add2`.
   - With Base's numbers the same code returns (`p01_nonconcrete_var`): `Int + Float64` has a method and its result is
     in the union. Base's promotion hides the case.
   - `zero(T)` at the union: refused where every run raises. `add2` is not: two `Meters` return.
   - The build's check excuses a call at a union where one part has a method (traits §14). That excuse is what lets
     the mixed pair through.

2. **The order of types is no order any more.**
   - The rule: a membership adds subtype answers and no type equalities (compiler §4.5); a normal form reads declared
     supertypes only (§4.9).
   - Ran (`p02_equality`): with `S` a member of `X` by `@implement`: `Union{X,S} <: X` and `X <: Union{X,S}`;
     `Union{X,S} == X` is true and `Vector{Union{X,S}} == Vector{X}` is false. Plain Julia: `Union{X,S} === X`.
   - Transitivity fails: `Vector{Union{X,S}} <: A` and `A <: Vector{X}` for `A = Vector{T} where {X<:T<:X}`, and
     `Vector{Union{X,S}} <: Vector{X}` is false.
   - Dispatch and `<:` part: `g(::A)` at a `Vector{Union{X,S}}` is a `MethodError`, though `Vector{Union{X,S}} <: A`.
   - The two ways to join give two type identities: `Union{X,D} === X` for `struct D <: X`.
   - **A hang** (`p22_join_hang`): `typejoin(S, D)`, `S` a member by `@implement` alone and `D` by its definition,
     never returns; `[S(), D()]` reaches it, inside inference. Base's `typejoin` asks `a <: wrapper` and then walks
     `a`'s declared supertypes to that name (`promotion.jl:107`). The pattern: code of Julia that takes `<:` to mean
     "the name is on the chain".

3. **What a membership promises is judged by what inference happens to give, and it is kept by refusing other
   owners' methods.**
   - The rule: a serving method's result infers within the declared result; a later method that would end that is
     refused and deleted (traits §5.10).
   - Ran (`p05_inference_decides`, `p12_refused_for_another`): a member's method calls `weight(b.x)` at a field typed
     `Any`; `weight` has three methods, each returns an `Int`; inferred `Int`, the membership stands. Another module
     adds `weight(::Mine) = 4` for its own type. It is refused with `ImplementError` ("infers its result as Any,
     outside the declared Int64") and does not exist: `weight(Mine())` is a `MethodError`, and the module fails to
     load. The cause is inference's limit of three methods. With four methods from the start the type cannot join.
     With the serving method written `::Int` nothing is refused. Plain Julia: the fourth method is taken, `sz` runs.

4. **An associated type's equation is checked once.**
   - The rule: "An equation always holds" (traits §3.2).
   - Ran (`p04_assoc_equation`): `Bag` joins `Iterable{Float64}` with `eltype(Bag) = Float64`. A later
     `Base.eltype(::Type{Bag}) = Float32` is accepted. Then `Bag <: Iterable{Float64}` still, `eltype(Bag)` is
     `Float32`, one method sees `(T, eltype(xs)) == (Float64, Float32)`, and a box answers `Float64` where its object
     answers `Float32`. An operation's later method is refused; an equation's function has no such record.

5. **`Callable`: the bound says nothing, and its argument type is read a third way.**
   - Ran (`p10_callable`, `p13_callable_union`): `typeof(sin) <: Callable{Tuple{String},Missing}` is true. A function
     with a method for `Float64` and one for `Missing` cannot be boxed at `Callable{Tuple{Union{Float64,Missing}},…}`:
     the box asks for one method that covers the union (`hasmethod`), and the error says "ambiguous". A box at
     `(Real)->Real` is no `Callable{Tuple{Int},Real}`: no variance. `S` in `Callable{Tuple{T},S}` is bound by no call.
   - So a union has three readings: at a call each part dispatches alone; at a bound it is in the set where each
     part is; at a `Callable` one method must take it whole.

6. **Unions as "a value or none".**
   - Ran (`p17_union_collapses`, `p15_what_code_sees_of_T`): `lookup(v::Vector{T}, i)::Union{T,Nothing}` and
     `found(v, i) = lookup(v, i) !== nothing` pass; at `Vector{Union{Int,Nothing}}` a stored `nothing` is "not found".
     `q8(v::Vector{Union{T,Missing}})` passes; at `Vector{Missing}` it raises `UndefVarError: T`. Generic code may ask
     `isconcretetype(T)`, `T isa Union`, `Missing <: T`, `nonmissingtype(T)`: all pass, typed and not uniform in `T`.

7. **A variable has no kind.**
   - Ran (`p06_kinds`): `nd(a::Array{T,N})::Int where {T,N} = N` is refused (it is right for every array).
     `pv(::Val{T}) where {T} = length(Vector{T}())` passes and raises at `Val(1)`. `vlen(::Val{N}) = N::Int` passes
     with the result `Union{}`.

8. **A set that shrinks.**
   - Ran (`p09_membership_taken_back`): after `delete_membership(Sh, C)` a `Vector{Sh}` holds a `C`. Compiled
     `v[1] isa Sh` is `true`, the same at the top level is `false`; `x::Sh` passes compiled and raises interpreted;
     `copy(v)` works and `Sh[x for x in v]` raises.

9. **Looked at and found consistent so far.**
   - Specificity, closed over open (`p03_specificity`): the same answer at an argument, inside `Vector{<:…}`,
     `Type{<:…}`, `Ref{<:…}`, a tuple, a `where` variable, a vararg; ties where each method wins at one place.
   - Promotion against `Self` (`p16_abstract_bound`): `x + 1` at `T <: IntegerLike` is refused for a result `T`
     (no declared conversion back); two variables under `Arithmetic` do not add; a variable under `Number` or `Real`
     is refused by rule 6.

10. **Not run yet:** the battery over the order's laws (`p11_order_battery`; it hung with `p02`, to be cut);
    intersections beyond a few lines; type values; `Nothing` as a result; the number 4 in "a declared type".

Small, beside the list: `fully_typed(f, types)` at a signature no method takes answers `true` (first run of `p21`,
before the memberships stood).
