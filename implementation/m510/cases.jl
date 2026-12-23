# m510 (E-881): an answer "no membership holds", asked by compiled code before the memberships that make it hold, in every
# order of them.      cases.jl <case | list>
# A case is a history of declarations and a set of questions. Each question is asked by an old caller, compiled before the
# first declaration, after each step, by a caller compiled then, and at the end by every caller in every older world. The
# answers wanted are written down with the case, never asked of Julia. "late" is a caller first compiled at the end, in an
# older world, then asked in the last one. In the end the last step is taken back, and declared again.
using TraitWorld
@trait Q; @trait Q0; @trait R; @trait R2; @trait S1; @trait P{E}
struct HT end; struct HU end; struct Fi{T<:Q}; x::Int; end; struct Fw{A,T<:Q}; x::Int; end; struct Fv{T<:Vector{<:Q}}; x::Int; end
struct Fx{T<:Q}; x::T; end; struct Two{A,B}; end; abstract type AB{T} end; struct Sub{T} <: AB{T}; end
struct No{T}; v::Union{Nothing,Fi{T}}; end
const V = Vector
# the ways an answer is asked of the type T, against the set Q: name => (source of a zero-argument function's body, answer when
# no membership holds, when one does). `mk(T)` is a value of T that inference sees the type of; `BOX[]` one it does not.
mk(::Type{T}) where {T} = T <: Array ? T(undef, 0) : T.instance
mk(::Type{Tuple{HT}}) = (HT(),)
@trait PB{E<:R}                                                     # a set whose parameter has a bound
for i in 1:18; eval(:(@trait $(Symbol(:L, i)))); i > 1 && eval(:(@implement $(Symbol(:L, i)) $(Symbol(:L, i - 1)))); end
const BOX = Ref{Any}(nothing); const BOX2 = Ref{Any}(nothing)
gq(x::V) = 1; gq(x::Two) = 1; gq(x::Sub) = 1; gq(x::HT) = 1; gq(x::Tuple) = 1; gq(x::Int) = 3
dq(x::Q) = 1; dq(x) = 2
dt(x::Tuple{Q,Int}) = 1; dt(x) = 2
du(x::Union{Q,Int}) = 1; du(x) = 2
dn(x::V{<:Q}) = 1; dn(x) = 2
dv(xs::Q...) = 1; dv(xs...) = 2
only1(x::Q) = 1
h1(::Type{T}, y::Fi{T}) where {T} = 1
h2(::Type{T}, y::V{Fi{T}}) where {T} = 1
h3(::Type{T}, y::Union{Nothing,Fi{T}}) where {T} = 1
h4(::Type{T}, y::Tuple{Fi{T},Int}) where {T} = 1
h5(::Type{T}, y::S) where {T,S<:Fi{T}} = 1
h6(::Type{T}, ys::Fi{T}...) where {T} = 1
h7(y::Fi{T}, x::T) where {T} = 1
h8(y::Fv{T}, x::T) where {T} = 1
h9(::Type{T}, y::Fw{Int,T}) where {T} = 1
h10(::Type{T}, y::Fv{V{T}}) where {T} = 1
h11(::Type{T}, y::Type{Fi{T}}) where {T} = 1
h12(::Type{T}, y::Fi{T}) where {T} = 1; h12(::Type{T}, y) where {T} = 2
WAYS(T) = Pair{String,Any}[
    "sub" => (:($T <: Q), false, true),
    "sub tuple" => (:(Tuple{$T,Int} <: Tuple{Q,Int}), false, true),
    "sub union" => (:(Union{$T,Nothing} <: Union{Q,Nothing}), false, true),
    "sub nested" => (:(V{$T} <: V{<:Q}), false, true),
    "sub nested tuple" => (:(Tuple{V{$T}} <: Tuple{V{<:Q}}), false, true),
    "sub type" => (:(Type{$T} <: Type{<:Q}), false, true),
    "isa" => (:(mk($T) isa Q), false, true),
    "isa tuple" => (:((mk($T), 1) isa Tuple{Q,Int}), false, true),
    "isa union" => (:(mk($T) isa Union{Q,Int}), false, true),
    "isa nested" => (:($T[] isa V{<:Q}), false, true),
    "isa type" => (:($T isa Type{<:Q}), false, true),
    "apply" => (:(Fi{$T}), :raises, :type),
    "apply inside" => (:(V{Fi{$T}}), :raises, :type),
    "apply union" => (:(Union{Nothing,Fi{$T}}), :raises, :type),
    "apply try" => (:(try Fi{$T}; 1 catch; 2 end), 2, 1),
    "apply second" => (:(Fw{Int,$T}), :raises, :type),
    "apply nested" => (:(Fv{V{$T}}), :raises, :type),
    "apply field" => (:(No{$T}), :raises, :type),
    "match" => (:(dq(mk($T))), 2, 1),
    "match only" => (:(only1(mk($T))), :raises, 1),
    "match tuple" => (:(dt((mk($T), 1))), 2, 1),
    "match union" => (:(du(mk($T))), 2, 1),
    "match nested" => (:(dn($T[])), 2, 1),
    "match vararg" => (:(dv(mk($T), mk($T))), 2, 1),
    "query" => (:(BOX2[] = mk($T); gq(BOX2[]::Q)), :raises, 1),
    "query union" => (:(BOX2[] = mk($T); gq(BOX2[]::Union{Q,Int})), :raises, 1),
    "hasmethod" => (:(hasmethod(only1, Tuple{$T})), false, true),
]
# finding 501's: a method whose signature applies a bound type to its variable, called with a value inference does not know.
# `arg` is made after the memberships; before, the box holds `nothing` and the call raises
MEETS(T) = Pair{String,Any}[
    "meet" => (:(h1($T, BOX[])), :(Fi{$T}(1))),
    "meet vector" => (:(h2($T, BOX[])), :(Fi{$T}[])),
    "meet union" => (:(h3($T, BOX[])), :(Fi{$T}(1))),
    "meet tuple" => (:(h4($T, BOX[])), :((Fi{$T}(1), 1))),
    "meet where" => (:(h5($T, BOX[])), :(Fi{$T}(1))),
    "meet vararg" => (:(h6($T, BOX[])), :(Fi{$T}(1))),
    "meet value" => (:(h7(BOX[], mk($T))), :(Fi{$T}(1))),
    "meet value nested" => (:(h8(BOX[], $T[])), :(Fv{V{$T}}(1))),
    "meet second" => (:(h9($T, BOX[])), :(Fw{Int,$T}(1))),
    "meet nested" => (:(h10($T, BOX[])), :(Fv{V{$T}}(1))),
    "meet type" => (:(h11($T, BOX[])), :(Fi{$T})),
    "meet other" => (:(h12($T, BOX[])), :(Fi{$T}(1))),
]
# the histories: name => (the type asked, the steps, the step after which it is a member; 0 is never), a step a source text
# (the library declares a family with a union bound once per component: the runtime's own declaration here, finding 525)
LOW(X, p) = "ccall(:jl_declare_membership, Any, (Any, Any, Any, Any, Any), $p, $X, Main, nothing, :self)"
const HIST = [
    "direct" => (HT, ["@implement Q HT"], 1),
    "family first" => (V{HT}, ["@implement Q V{T} where {T<:R}", "@implement R HT"], 2),
    "element first" => (V{HT}, ["@implement R HT", "@implement Q V{T} where {T<:R}"], 2),
    "other element" => (V{HT}, ["@implement Q V{T} where {T<:R}", "@implement R HU"], 0),
    "depth 2" => (V{V{HT}}, ["@implement Q V{T} where {T<:R}", "@implement R V{T} where {T<:R2}", "@implement R2 HT"], 3),
    "depth 2, reversed" => (V{V{HT}}, ["@implement R2 HT", "@implement R V{T} where {T<:R2}", "@implement Q V{T} where {T<:R}"], 3),
    "depth 2, middle last" => (V{V{HT}}, ["@implement Q V{T} where {T<:R}", "@implement R2 HT", "@implement R V{T} where {T<:R2}"], 3),
    "depth 3" => (V{V{V{HT}}}, ["@implement Q V{T} where {T<:R}", "@implement R V{T} where {T<:R2}", "@implement R2 V{T} where {T<:S1}", "@implement S1 HT"], 4),
    "own bound" => (V{V{HT}}, ["@implement Q V{T} where {T<:Q}", "@implement Q HT"], 2),
    "set joins the bound" => (V{HT}, ["@implement Q V{T} where {T<:R}", "@implement R2 HT", "@implement R R2"], 3),
    "set joins, element last" => (V{HT}, ["@implement Q V{T} where {T<:R}", "@implement R R2", "@implement R2 HT"], 3),
    "family at a lower set" => (V{HT}, ["@implement Q0 V{T} where {T<:R}", "@implement Q Q0", "@implement R HT"], 3),
    "lower set joins last" => (V{HT}, ["@implement Q0 V{T} where {T<:R}", "@implement R HT", "@implement Q Q0"], 3),
    "two parameters" => (Two{Int,HT}, ["@implement Q Two{A,B} where {A,B<:R}", "@implement R HT"], 2),
    "two parameters, both" => (Two{HU,HT}, ["@implement Q Two{A,B} where {A<:R2,B<:R}", "@implement R HT", "@implement R2 HU"], 3),
    "nested bound" => (V{V{HT}}, ["@implement Q V{T} where {T<:V{<:R}}", "@implement R HT"], 2),
    "union bound" => (V{HT}, [LOW("Q", "V{T} where {T<:Union{R,Int}}"), "@implement R HT"], 2),
    "abstract family" => (Sub{HT}, ["@implement Q AB{T} where {T<:R}", "@implement R HT"], 2),
    "set with a parameter" => (V{HT}, ["@implement Q V{T} where {T<:P{Int}}", "@implement P{Int} HT"], 2),
    "bound of the set's parameter" => (V{HT}, ["@implement PB{T} V{T} where {T}", "@implement Q PB", "@implement R HT"], 3),
    "set below, by its parameter" => (V{HT}, ["@implement Q P{T} where {T<:R}", "@implement P{HU} V{HT}", "@implement R HU"], 3),
    "a tuple of members" => (Tuple{HT}, ["@implement Q Tuple{R}", "@implement R HT"], 2),
    "18 sets" => (HT, ["@implement Q L18", "@implement L1 HT"], 2),
    "18 sets, a family" => (V{HT}, ["@implement Q L18", "@implement L1 V{T} where {T<:R}", "@implement R HT"], 3),
    "parameter of the set" => (V{HT}, ["@implement Q V{T} where {T<:P{Int}}", "@implement P{Bool} HT"], 0),
]
ask(f, w = nothing) = try r = w === nothing ? Base.invokelatest(f) : Base.invoke_in_world(w, f); r isa Type ? :type : r catch e
    e isa TypeError || e isa MethodError ? :raises : (:error, first(sprint(showerror, e), 80)) end
nbad = 0; nask = 0
function check(q, who, r, want)
    global nask += 1; r === want && return; global nbad += 1; nbad <= 60 && println("  WRONG ", q, ", ", who, ": ", r, ", wanted ", want); flush(stdout)
end
function run(name, only = nothing)
    T, steps, at = Dict(HIST)[name]; log = Any[]
    ways = [w for w in WAYS(T) if only === nothing || w[1] == only]; meets = [w for w in MEETS(T) if only === nothing || w[1] == only]
    old = [eval(:(() -> $(w[2][1]))) for w in ways]; mold = [eval(:(() -> $(m[2][1]))) for m in meets]
    late = [eval(:(() -> $(w[2][1]))) for _ in 0:length(steps), w in ways]
    BOX[] = 2.0
    for f in mold; ask(f); end
    for s in 0:length(steps)
        s > 0 && eval(Meta.parse(steps[s])); held = at > 0 && s >= at; push!(log, (Base.get_world_counter(), held))
        for (f, (q, (src, no, yes))) in zip(old, ways)
            check(q, "old, step $s", ask(f), held ? yes : no); check(q, "new, step $s", ask(eval(:(() -> $src))), held ? yes : no)
        end
        for (f, (q, (src, arg))) in zip(mold, meets)
            BOX[] = held ? ask(eval(:(() -> ($arg,)))) : 2.0; held && (BOX[] = BOX[][1])
            want = held ? 1 : q == "meet other" ? 2 : :raises
            check(q, "old, step $s", ask(f), want); check(q, "new, step $s", ask(eval(:(() -> $src))), want)
        end
    end
    for (w, held) in log, (f, (q, (src, no, yes))) in zip(old, ways); check(q, "old, in world of step", ask(f, w), held ? yes : no); end
    for (s, (w, held)) in enumerate(log), (k, (q, (src, no, yes))) in enumerate(ways)
        check(q, "late, in world of step $(s - 1)", ask(late[s, k], w), held ? yes : no); check(q, "late $(s - 1), at the end", ask(late[s, k]), at > 0 ? yes : no)
    end
    at == 0 && return
    X, p = match(r"^@implement (\S+) (.*)$", steps[end]).captures
    for (what, src, held) in (("ended", "delete_membership($X, $p)", false), ("again", steps[end], true)), _ in 1:1
        eval(Meta.parse(src))
        for (f, (q, (src, no, yes))) in zip(old, ways); check(q, what, ask(f), held ? yes : no); check(q, "$what, new", ask(eval(:(() -> $src))), held ? yes : no); end
        held && for (f, (q, _)) in zip(mold, meets); BOX[] = ask(eval(:(() -> ($(Dict(MEETS(T))[q][2]),)))); BOX[] = BOX[][1]; check(q, what, ask(f), 1); end
    end
end
if ARGS[1] == "list"; foreach(h -> println(h[1]), HIST)
elseif ARGS[1] == "ways"; foreach(w -> println(w[1]), [WAYS(HT); MEETS(HT)])
else; run(ARGS[1], length(ARGS) > 1 ? ARGS[2] : nothing); println(rpad(join(ARGS, ", "), 44), " DONE asked ", nask, ", wrong ", nbad, nbad == 0 ? "  right" : "  WRONG"); end
