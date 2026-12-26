# recres pushpop foldr stateful
module G1
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x::Any, n::Int) = deepr(x, 2)
@noinline r2(x::Any, n::Int) = (push!(BAG, x); pop!(BAG))
@noinline r3(x, n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline r4(@nospecialize(x), n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# keyerr finalobj foldl
module G2
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline r2(x, n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline r3(x::Any, n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# getbang index index
module G3
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = get!(() -> x, Dict{Int,Any}(), n)
@noinline r2(@nospecialize(x), n::Int) = (t = (n, x, 2.0); getfield(t, n > 90 ? 3 : 2))
@noinline r3(x::Any, n::Int) = (t = (n, x, 2.0); getfield(t, n > 90 ? 3 : 2))
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# keys copyset nested union
module G4
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (d = IdDict{Any,Int}(); d[x] = 1; first(keys(d)))
@noinline r2(@nospecialize(x), n::Int) = (w = Vector{Animal}(undef, 1); copyto!(w, Any[x]); w[1])
@noinline r3(x, n::Int) = (r = Any[Any[Any[x]]]; ((r[1]::Vector{Any})[1]::Vector{Any})[1])
@noinline r4(x, n::Int) = Maybe(x::Animal).a
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# immdict getbang global
module G5
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x::Any, n::Int) = (d = Base.ImmutableDict{Symbol,Any}(:a, n); Base.ImmutableDict{Symbol,Any}(d, :b, x)[:b])
@noinline r2(@nospecialize(x), n::Int) = get!(() -> x, Dict{Int,Any}(), n)
@noinline r3(@nospecialize(x), n::Int) = (global LAST = x; LAST)
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Pet('a'); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# keyerr replace getbang invoke
module G6
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x::Any, n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline r2(@nospecialize(x), n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline r3(x::Any, n::Int) = get!(() -> x, Dict{Int,Any}(), n)
@noinline r4(@nospecialize(x), n::Int) = (push!(BAG, n); invoke(other, Tuple{Any,Int}, x, n); pop!(BAG))
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Dog(Int8(1)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# boxvar atomicswap taskfail excstack
module G7
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (y = nothing; f = z -> (y = z; n); f(x); y)
@noinline r2(@nospecialize(x), n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r3(x::Any, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline r4(@nospecialize(x), n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# memcopy replace insert copyset
module G8
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (m = Memory{Any}(undef, 2); m[1] = x; copy(m)[1])
@noinline r2(x, n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline r3(x, n::Int) = (v = Any[n, n]; insert!(v, 2, x); deleteat!(v, 1); v[1])
@noinline r4(@nospecialize(x), n::Int) = (w = Vector{Animal}(undef, 1); copyto!(w, Any[x]); w[1])
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# global notify weak index
module G9
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (global LAST = x; LAST)
@noinline r2(x, n::Int) = (r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline r4(x::Any, n::Int) = (t = (n, x, 2.0); getfield(t, n > 90 ? 3 : 2))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# enumerate view excstack keyerr
module G10
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)
@noinline r2(@nospecialize(x), n::Int) = view(Any[n, x], 2:2)[1]
@noinline r3(@nospecialize(x), n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline r4(x, n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Cat{Union{Int,Nothing}}(n, 2.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recstore enumerate
module G11
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline r2(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Cat{Union{Int,Nothing}}(n, 2.0); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# taskfail loadslot replace excstack
module G12
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x::Any, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline r2(x::Any, n::Int) = (s = Slot(x, 1); GC.@preserve s unsafe_load(Ptr{Any}(pointer_from_objref(s))))
@noinline r3(@nospecialize(x), n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline r4(x::Any, n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# loadvec boxvar union invoke
module G13
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline r2(@nospecialize(x), n::Int) = (y = nothing; f = z -> (y = z; n); f(x); y)
@noinline r3(@nospecialize(x), n::Int) = Maybe(x::Animal).a
@noinline r4(x, n::Int) = (push!(BAG, n); invoke(other, Tuple{Any,Int}, x, n); pop!(BAG))
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recres recres getdef atomicswap
module G14
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r2(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r3(x::Any, n::Int) = get(Dict{Int,Any}(), n, x)
@noinline r4(x::Any, n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicswap taskfail
module G15
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r2(x, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# something recres loadslot
module G16
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = something(nothing, Some{Any}(x))
@noinline r2(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(x, 1); GC.@preserve s unsafe_load(Ptr{Any}(pointer_from_objref(s))))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# finally_ nth atomicswap getdef
module G17
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (r = Slot(1, 1); try; r.a = 1; finally; r.a = x; end; r.a)
@noinline r2(@nospecialize(x), n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline r3(@nospecialize(x), n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r4(x::Any, n::Int) = get(Dict{Int,Any}(), n, x)
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Dog(Int8(1)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# unionmem view
module G18
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (v = Vector{Union{Int,Animal}}(undef, 2); v[1] = n; v[2] = x::Animal; v[2])
@noinline r2(@nospecialize(x), n::Int) = view(Any[n, x], 2:2)[1]
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Pet('a'); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# notify something tls union
module G19
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)
@noinline r2(x, n::Int) = something(nothing, Some{Any}(x))
@noinline r3(@nospecialize(x), n::Int) = (task_local_storage(:k, x); task_local_storage(:k))
@noinline r4(x::Any, n::Int) = Maybe(x::Animal).a
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Pet('a'); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# enumerate replace
module G20
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)
@noinline r2(x, n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Dog(Int8(1)); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# dictpair excstack atomicmem foldl
module G21
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (d = Dict{Int,Any}(); d[1] = x; r = nothing; for (k, v) in d; r = v; end; r)
@noinline r2(x, n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline r3(x, n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline r4(@nospecialize(x), n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Cat{Union{Int,Nothing}}(n, 2.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# zip unionmem dictpair atomicmem
module G22
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)
@noinline r2(x::Any, n::Int) = (v = Vector{Union{Int,Animal}}(undef, 2); v[1] = n; v[2] = x::Animal; v[2])
@noinline r3(x, n::Int) = (d = Dict{Int,Any}(); d[1] = x; r = nothing; for (k, v) in d; r = v; end; r)
@noinline r4(@nospecialize(x), n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = (n > 5 ? Dog(n) : Pet((n, n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# notify excstack
module G23
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)
@noinline r2(x, n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Cat{Union{Int,Nothing}}(n, 2.0); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recres excstack unionmem weak
module G24
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r2(x, n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline r3(x, n::Int) = (v = Vector{Union{Int,Animal}}(undef, 2); v[1] = n; v[2] = x::Animal; v[2])
@noinline r4(@nospecialize(x), n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# finally_ immdict
module G25
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (r = Slot(1, 1); try; r.a = 1; finally; r.a = x; end; r.a)
@noinline r2(x::Any, n::Int) = (d = Base.ImmutableDict{Symbol,Any}(:a, n); Base.ImmutableDict{Symbol,Any}(d, :b, x)[:b])
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# dictpair union replace append
module G26
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (d = Dict{Int,Any}(); d[1] = x; r = nothing; for (k, v) in d; r = v; end; r)
@noinline r2(@nospecialize(x), n::Int) = Maybe(x::Animal).a
@noinline r3(x::Any, n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline r4(x::Any, n::Int) = (v = Any[n]; append!(v, Any[x]); v[end])
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recstore append copyset
module G27
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline r2(x::Any, n::Int) = (v = Any[n]; append!(v, Any[x]); v[end])
@noinline r3(x::Any, n::Int) = (w = Vector{Animal}(undef, 1); copyto!(w, Any[x]); w[1])
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# zip nth keyerr copyto
module G28
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x::Any, n::Int) = (r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)
@noinline r2(@nospecialize(x), n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline r3(@nospecialize(x), n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline r4(@nospecialize(x), n::Int) = (w = Vector{Any}(undef, 2); copyto!(w, 1, Any[x, n], 1, 2); w[1])
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = (n > 5 ? Dog(n) : Pet((n, n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# modify atomicmem taskfail
module G29
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(x, n::Int) = (s = Atom(Bad(x)); (@atomic s.a (((o, y) -> (o::Bad).v)) n); (@atomic s.a))
@noinline r2(@nospecialize(x), n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline r3(x, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# replace taskfail finalobj loadvec
module G30
using TraitWorld
@trait Animal begin
    legs(::Self)::Int
end
struct Dog{T}; x::T; end
legs(p::Dog{T}) where {T} = 4
@implement Animal Dog{T} where {T}
struct Pet{T}; x::T; end
legs(p::Pet{T}) where {T} = 40
@implement Animal Pet{T} where {T}
struct Cat{T}; x::T; y::Float64; end
legs(p::Cat{T}) where {T} = 60 + round(Int, p.y)
@implement Animal Cat{T} where {T}
loud(d::Dog{T}) where {T} = 1 + kind(T); loud(d::Pet{T}) where {T} = 41 + kind(T); loud(d::Cat{T}) where {T} = 61 + round(Int, d.y)
both(@nospecialize(x)) = (a = x::Animal; 1000 * loud(a) + legs(a))
const HOLD = Base.RefValue{Any}(nothing)
@noinline forget(@nospecialize(x)) = (HOLD[] = x; HOLD[])
kind(::Type{T}) where {T} = T === Int ? 1 : T === Int8 ? 2 : T === Any ? 3 : 4
mutable struct Slot; a::Any; b::Any; end
mutable struct Atom; @atomic a::Any; end
struct Bad <: Exception; v::Any; end
struct Maybe; a::Union{Nothing,Animal}; end
struct Conv; a::Animal; end
Base.convert(::Type{Animal}, x::Bad) = x.v::Animal
const BAG = Any[]
global LAST::Any = nothing
@noinline deep(s::Slot, x, k::Int)::Int = k == 0 ? (setfield!(s, :b, x); 0) : deep(s, x, k - 1)
@noinline deepr(x, k::Int) = k == 0 ? x : deepr(x, k - 1)
@noinline mayfail(n::Int) = n < 90 ? error("x") : n
@noinline pass_(@nospecialize(x)) = x
@noinline other(x::Any, n::Int) = (BAG[end] = x; 1)
@noinline other(x::Animal, n::Int) = 2

@noinline r1(@nospecialize(x), n::Int) = (s = Atom(n); r = (@atomicreplace s.a n => x); (@atomic s.a))
@noinline r2(x::Any, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline r4(@nospecialize(x), n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Cat{Union{Int,Nothing}}(n, 2.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
function (@main)(args::Vector{String})
    println(Core.stdout, "G1"); try; G1.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G2"); try; G2.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G3"); try; G3.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G4"); try; G4.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G5"); try; G5.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G6"); try; G6.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G7"); try; G7.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G8"); try; G8.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G9"); try; G9.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G10"); try; G10.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G11"); try; G11.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G12"); try; G12.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G13"); try; G13.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G14"); try; G14.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G15"); try; G15.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G16"); try; G16.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G17"); try; G17.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G18"); try; G18.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G19"); try; G19.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G20"); try; G20.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G21"); try; G21.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G22"); try; G22.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G23"); try; G23.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G24"); try; G24.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G25"); try; G25.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G26"); try; G26.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G27"); try; G27.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G28"); try; G28.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G29"); try; G29.run(args); catch; println(Core.stdout, "RAISED"); end
    println(Core.stdout, "G30"); try; G30.run(args); catch; println(Core.stdout, "RAISED"); end
    return 0
end
