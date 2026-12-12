# Gate (W-192 FT-2, rule 7; traits §14.1, compiler §7.1): the opaque stand-in.
# - `x === y` at two values of one stand-in does not fold (it folds at a singleton: the control);
# - the review's P2, `total2(c::Col2{T}) where {T}` adding cells, is refused at its check signature, where the
#   definition-time check at the box passes it at `Float64` (traits §7.3's sample);
# - the design's `mymap` passes, and a `swap!` over a `Vector{T}`;
# - a disguised type test narrows: `isnothing(x)` checks its branch at `Nothing`; an assertion narrows the rest;
# - a trait's open parameter at a place is an existential: two values read from the place are opened at two
#   stand-ins, so code mixing them is caught; at one stand-in it passes (the control);
# - a test by methods and a generated function at an open value are faults;
# - a declared function's call at a stand-in has its declared result in fully typed code (compiler §7.1, C-173);
# - and the package check accepts it (traits §14.3; the Fable review of 2026-12-11, finding 6): generic methods that
#   compare (`==` at a variable bounded by `Base.Equatable`, at its box; `isequal` at an unbounded one), hash,
#   print and `repr` a value of their variable, and that call another package's declared function, the module's own,
#   and one whose declared result names the variable, pass in `@enforce_fully_typed`; a branch on `==` at an unbounded
#   variable (a `BoolLike`) and a declared call no method covers (`isless`) are faults (the review of FT-S2, U1, U2).
# project: TraitWorld
#     julia --project=<TraitWorld tree> n82_opaque_stand_in.jl
using Test, TraitWorld
const TW = TraitWorld
using TraitWorld: Opaque, OpaqueBits

module G
using TraitWorld
@trait_module bounded = false
export Col2, clen2, cget2, total2, mymap, swap!, same, dn, dm, dnum, wider, bym, ug, Col3, n3, get3, put3!, Tab3, mix3!
@trait Col2{T} begin
    T = eltype(Self)
    clen2(c::Col2)::Int
    cget2(c::Col2{T}, i::Int)::T
end
@implement Col2{T} Vector{T} where {T} begin
    clen2(c) = length(c)
    cget2(c, i) = c[i]
end
total2(c::Col2{T}) where {T} = (s = cget2(c, 1); for i in 2:clen2(c); s = s + cget2(c, i); end; s)
function mymap(f::Dynamic{Callable{Tuple{T}, S}}, v::Vector{T}) where {T, S}   # S bound by the box at a stated signature (traits §9)
    out = Vector{S}(undef, length(v))
    for i in eachindex(v)
        out[i] = f(v[i])
    end
    return out
end
function swap!(v::Vector{T}, i::Int, j::Int) where {T}
    v[i], v[j] = v[j], v[i]
    return v
end
same(x::T, y::T) where {T} = x === y ? 1 : 2
dn(x::T) where {T} = isnothing(x) ? x + 1 : 0          # a disguised test; its branch at `Nothing` has no method
dm(x::T) where {T} = ismissing(x) ? 1 : 0              # a disguised test whose branch is fine
dnum(x::T) where {T} = x isa Number ? x + 1 : 0        # `Number` promises no `+` that closes
wider(x::T) where {T} = (x::Float64) + 1.0             # an assertion: the rest is read at `Float64`
bym(x::T) where {T} = hasmethod(length, Tuple{T}) ? 1 : 2
@generated gen(x) = :(1)
ug(x::T) where {T} = gen(x)
@trait Col3{T} begin
    T = eltype(Self)
    n3(c::Col3)::Int
    get3(c::Col3{T}, i::Int)::T
    put3!(c::Col3{T}, x::T)::Nothing
end
@implement Col3{T} Vector{T} where {T} begin
    n3(c) = length(c)
    get3(c, i) = c[i]
    put3!(c, x) = (push!(c, x); nothing)
end
struct Tab3
    cols::Vector{Col3}
end
mix3!(t::Tab3) = put3!(t.cols[1], get3(t.cols[2], 1))  # a cell of one column into another
copy3!(c::Col3{T}) where {T} = put3!(c, get3(c, 1))     # one value opened by a method at `Col3{T}`
dup3!(t::Tab3) = copy3!(t.cols[1])
end

# --- `===` at two values of one stand-in -------------------------------------------------------------------------------
struct Single end
branches(f, ts) = count(st -> st isa Core.GotoIfNot, Base.code_typed(f, ts)[1].first.code)
@test branches(G.same, (Single, Single)) == 0           # the control: a singleton folds `x === y`
@test branches(G.same, (Opaque{1}, Opaque{1})) == 1
@test branches(G.same, (OpaqueBits{1}, OpaqueBits{1})) == 1
@test Base.return_types(G.same, (Opaque{1}, Opaque{1}))[1] === Int
# the variable named `name` of a check
kof(c, name) = only(v.k for v in c.vars if v.name == name)
cs = check_signature(only(methods(G.same)))
@test cs.sig == Tuple{typeof(G.same), Opaque{1}, Opaque{1}}
println("x === y: folds at a singleton, not at Opaque{1} nor OpaqueBits{1}")

# --- P2: refused at the stand-in, passed by the sample of traits §7.3 -------------------------------------------------
m2 = only(methods(G.total2))
@test TW.box_signature(m2) == Tuple{typeof(G.total2), Dynamic{G.Col2{Float64}}}
@test isempty(check_at_box(m2))                         # today's sample passes it
c = check_method(m2)
println("total2 at ", c.sig, ": ", c.verdicts, " ", [f.what for f in c.faults])
@test c.sig == Tuple{typeof(G.total2), Dynamic{G.Col2{Opaque{1}}}}
@test !isfullytyped(c)
@test any(f -> f.kind in (:nomethod, :refusal) && occursin("+", f.what) && f.k == kof(c, "T"), c.faults)
@test c.verdicts[kof(c, "T")] === :fault

# --- mymap and swap! pass ---------------------------------------------------------------------------------------------
c = check_method(only(methods(G.mymap)))
println("mymap at ", c.sig, ": ", c.verdicts, " result ", c.result, " ", [f.what for f in c.faults])
@test isfullytyped(c)
@test c.result == Vector{Opaque{kof(c, "S")}}
@test all(v -> c.verdicts[v.k] in (:parametric, :bounded, :none), c.vars)
c = check_method(only(methods(G.swap!)))
println("swap! at ", c.sig, ": ", c.verdicts, " ", [f.what for f in c.faults])
@test isfullytyped(c) && c.verdicts[kof(c, "T")] === :parametric

# --- a disguised test narrows -----------------------------------------------------------------------------------------
c = check_method(only(methods(G.dn)))
println("dn: ", [f.what for f in c.faults], " narrowed ", c.narrowed)
@test !isfullytyped(c) && c.verdicts[kof(c, "T")] === :fault
@test any(f -> occursin("Nothing", f.what) && occursin("+", f.what) && !isempty(f.branch), c.faults)
@test any(x -> occursin("isnothing", x) && occursin("Nothing", x), c.narrowed)
c = check_method(only(methods(G.dm)))
println("dm: ", [f.what for f in c.faults], " narrowed ", c.narrowed)
@test isfullytyped(c) && any(x -> occursin("Missing", x), c.narrowed)
c = check_method(only(methods(G.dnum)))
println("dnum: ", [f.what for f in c.faults], " narrowed ", c.narrowed)
@test !isfullytyped(c) && any(x -> occursin("Number", x), c.narrowed)
c = check_method(only(methods(G.wider)))
println("wider: ", [f.what for f in c.faults], " narrowed ", c.narrowed, " notes ", c.notes)
@test isfullytyped(c) && any(x -> occursin("Float64", x), c.narrowed) && any(x -> occursin("wider than its body", x), c.notes)

# --- a test by methods, a generated function -------------------------------------------------------------------------
c = check_method(only(methods(G.bym)))
@test any(f -> f.kind === :bymethods, c.faults)
c = check_method(only(methods(G.ug)))
@test any(f -> f.kind === :generated, c.faults)
println("a test by methods and a generated function at an open value: faults")

# --- an existential at a place ---------------------------------------------------------------------------------------
m3 = only(methods(G.mix3!))
c = check_method(m3)
println("mix3! (two values read from Tab3.cols): ", [f.what for f in c.faults], " vars ", [(v.name, c.verdicts[v.k]) for v in c.vars])
@test !isfullytyped(c)
@test any(f -> f.kind === :existential && occursin("put3!", f.what), c.faults)
for f in (G.copy3!, G.dup3!)                            # the control: one value opened, at one `T`
    c1 = check_method(only(methods(f)))
    println(nameof(f), ": ", [x.what for x in c1.faults])
    @test isfullytyped(c1)
end

# --- a declared function's call at a stand-in has its declared result in fully typed code (C-173) --------------------
module D
using TraitWorld
@warn_not_fully_typed @trait_module
export describe, use
@declare describe(x)::String
describe(x) = Base.inferencebarrier(string(x))    # infers Any (the definition hook warns): plain inference at Int says Any
use(x::T) where {T} = describe(x)
end
rt = Base.return_types(D.use, (Opaque{1},))[1]
rt0 = Base.return_types(D.use, (Int,))[1]
println("a declared function at a stand-in in fully typed code: ", rt, "; at Int: ", rt0)
@test rt === String

# --- the package check takes a declared function's call at an unbounded variable (finding 6) --------------------------
module OwnF6
using TraitWorld
@enforce_fully_typed @trait_module
export tag, keepv
@declare tag(x)::String
tag(x) = "a"
@declare keepv(x::T)::T where {T}
keepv(x::T) where {T} = x
end
module F6
using TraitWorld
import ..OwnF6
@enforce_fully_typed @trait_module
export countsame, countis, digest, describe, tagged, tagged2, renew!
function countsame(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
function countis(v::Vector{T}, x::T)::Int where {T}
    n = 0
    for y in v
        isequal(y, x) && (n += 1)
    end
    return n
end
function digest(v::Vector{T})::UInt where {T}
    h = UInt(0)
    for y in v
        h = hash(y, h)
    end
    return h
end
function describe(io::IO, v::Vector{T})::Nothing where {T}
    print(io, repr(v[1]), " ")
    show(io, v[end])
    println(io, v[1])
    return nothing
end
@declare tag2(x)::String
tag2(x) = "b"
function tagged(v::Vector{T})::String where {T}; return OwnF6.tag(v[1]); end
function tagged2(v::Vector{T})::String where {T}; return tag2(v[1]); end
function renew!(v::Vector{T})::Vector{T} where {T}; v[1] = OwnF6.keepv(v[1]); return v; end
end
r6 = check_fully_typed(F6; own = true)
println("F6's package check: ", isfullytyped(r6) ? "fully typed" : sprint(show, MIME"text/plain"(), r6), "; ", length(r6.methods), " entries")
@test isfullytyped(r6)
cs6 = check_signature(only(methods(F6.countsame)))
println("countsame's check signature: ", cs6.sig)
@test cs6.sig == Tuple{typeof(F6.countsame), Vector{Dynamic{Base.Equatable}}, Dynamic{Base.Equatable}}
@test F6.countsame([1, 2, 1], 1) == 2 && F6.countis(["a", "b"], "a") == 1 && F6.digest([1, 2]) isa UInt
# a branch needs a `Bool` (the review of FT-S2, U1): `==` at an unbounded variable is a `BoolLike`, and a branch on it is
# a fault; a declared call no method takes at the stand-in is one (U2)
module F6N
using TraitWorld
@warn_not_fully_typed @trait_module
export counteq, smaller
function counteq(v::Vector{T}, x::T)::Int where {T}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
smaller(x::T, y::T) where {T} = isless(y, x) ? y : x       # Base declares `isless`; no method covers a fresh type
end
rn = check_fully_typed(F6N; own = true)
tn = sprint(show, MIME"text/plain"(), rn)
println("F6N's package check: ", isfullytyped(rn) ? "fully typed" : "not fully typed")
@test !isfullytyped(rn)
@test occursin("a branch needs a `Bool`", tn) && occursin("isless", tn) && occursin("has no method at the open value", tn)
println("n82_opaque_stand_in: OK")
