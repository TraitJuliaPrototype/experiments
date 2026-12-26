# excstack atomicswap insert insert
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

@noinline r1(@nospecialize(x), n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline r2(x, n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r3(@nospecialize(x), n::Int) = (v = Any[n, n]; insert!(v, 2, x); deleteat!(v, 1); v[1])
@noinline r4(@nospecialize(x), n::Int) = (v = Any[n, n]; insert!(v, 2, x); deleteat!(v, 1); v[1])
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# boxvar taskfail getbang append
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

@noinline r1(x, n::Int) = (y = nothing; f = z -> (y = z; n); f(x); y)
@noinline r2(x, n::Int) = (t = Task(() -> throw(Bad(x::Animal))); schedule(t); try; fetch(t); catch e; ((e::TaskFailedException).task.result::Bad).v; end)
@noinline r3(@nospecialize(x), n::Int) = get!(() -> x, Dict{Int,Any}(), n)
@noinline r4(@nospecialize(x), n::Int) = (v = Any[n]; append!(v, Any[x]); v[end])
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Pet{Any}(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# weak finally_ finalobj nth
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

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline r2(x, n::Int) = (r = Slot(1, 1); try; r.a = 1; finally; r.a = x; end; r.a)
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline r4(x::Any, n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# stateful stateful nested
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

@noinline r1(@nospecialize(x), n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline r2(x::Any, n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline r3(@nospecialize(x), n::Int) = (r = Any[Any[Any[x]]]; ((r[1]::Vector{Any})[1]::Vector{Any})[1])
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# nth foldl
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

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline r2(@nospecialize(x), n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recstore foldl stateful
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

@noinline r1(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline r2(x, n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline r3(@nospecialize(x), n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicmem immdict stateful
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

@noinline r1(x::Any, n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline r2(x::Any, n::Int) = (d = Base.ImmutableDict{Symbol,Any}(:a, n); Base.ImmutableDict{Symbol,Any}(d, :b, x)[:b])
@noinline r3(x, n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = (n > 5 ? Dog(n) : Pet((n, n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recres pushpop getdef nth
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

@noinline r1(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r2(x, n::Int) = (push!(BAG, x); pop!(BAG))
@noinline r3(@nospecialize(x), n::Int) = get(Dict{Int,Any}(), n, x)
@noinline r4(x, n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = (n > 5 ? Dog(n) : Pet((n, n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# finalobj index weak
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

@noinline r1(x::Any, n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline r2(@nospecialize(x), n::Int) = (t = (n, x, 2.0); getfield(t, n > 90 ? 3 : 2))
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Pet{Any}(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicswap append dictpair recstore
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

@noinline r1(@nospecialize(x), n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r2(x, n::Int) = (v = Any[n]; append!(v, Any[x]); v[end])
@noinline r3(x::Any, n::Int) = (d = Dict{Int,Any}(); d[1] = x; r = nothing; for (k, v) in d; r = v; end; r)
@noinline r4(x::Any, n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# foldr keyerr foldl getdef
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

@noinline r1(@nospecialize(x), n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline r2(@nospecialize(x), n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline r3(@nospecialize(x), n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline r4(x::Any, n::Int) = get(Dict{Int,Any}(), n, x)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# channel0 loadvec recstore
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

@noinline r1(x, n::Int) = (c = Channel{Any}(0); t = @async put!(c, HOLD[]); HOLD[] = x; take!(c))
@noinline r2(@nospecialize(x), n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicswap stateful recstore something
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

@noinline r1(@nospecialize(x), n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r2(x::Any, n::Int) = (s = Iterators.Stateful(Any[n, x]); popfirst!(s); popfirst!(s))
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline r4(@nospecialize(x), n::Int) = something(nothing, Some{Any}(x))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Dog(Int8(1)); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# unionmem loadslot enumerate view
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

@noinline r1(x, n::Int) = (v = Vector{Union{Int,Animal}}(undef, 2); v[1] = n; v[2] = x::Animal; v[2])
@noinline r2(x::Any, n::Int) = (s = Slot(x, 1); GC.@preserve s unsafe_load(Ptr{Any}(pointer_from_objref(s))))
@noinline r3(x, n::Int) = (r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)
@noinline r4(x::Any, n::Int) = view(Any[n, x], 2:2)[1]
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# zip weak keyerr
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

@noinline r1(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)
@noinline r2(@nospecialize(x), n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline r3(@nospecialize(x), n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = Dog(Int8(1)); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# loadvec nth names union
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

@noinline r1(x, n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline r2(x::Any, n::Int) = (s = Slot(1, x); ccall(:jl_get_nth_field, Any, (Any, Csize_t), s, 1))
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(1, 2); k = n > 5 ? :a : :b; setproperty!(s, k, x); getproperty(s, k))
@noinline r4(@nospecialize(x), n::Int) = Maybe(x::Animal).a
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# notify loadvec foldr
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

@noinline r1(@nospecialize(x), n::Int) = (r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)
@noinline r2(@nospecialize(x), n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline r3(x::Any, n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# excstack finalobj recres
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

@noinline r1(@nospecialize(x), n::Int) = (try; throw(Bad(x)); catch; (current_exceptions()[end].exception::Bad).v; end)
@noinline r2(@nospecialize(x), n::Int) = (s = Slot(x, 1); finalizer(q -> (HOLD[] = q.a; nothing), s); finalize(s); HOLD[])
@noinline r3(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline sink(@nospecialize(x), n::Int)::Int = both(x)
run_(n::Int)::Int = (x = Pet(Int8(n)); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# recres tls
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

@noinline r1(x::Any, n::Int) = deepr(x, 2)
@noinline r2(x::Any, n::Int) = (task_local_storage(:k, x); task_local_storage(:k))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Pet{Any}(n); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# foldr something copyto enumerate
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

@noinline r1(x, n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline r2(x, n::Int) = something(nothing, Some{Any}(x))
@noinline r3(x, n::Int) = (w = Vector{Any}(undef, 2); copyto!(w, 1, Any[x, n], 1, 2); w[1])
@noinline r4(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in enumerate(Any[n, x]); i == 2 && (r = y); end; r)
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicswap nested nested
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

@noinline r1(x, n::Int) = (s = Atom(1); (@atomicswap s.a = x); (@atomicswap s.a = 2))
@noinline r2(x::Any, n::Int) = (r = Any[Any[Any[x]]]; ((r[1]::Vector{Any})[1]::Vector{Any})[1])
@noinline r3(x::Any, n::Int) = (r = Any[Any[Any[x]]]; ((r[1]::Vector{Any})[1]::Vector{Any})[1])
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Pet('a'); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# loadvec atomicmem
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

@noinline r1(x::Any, n::Int) = (v = Any[1, x]; GC.@preserve v unsafe_load(pointer(v), 2))
@noinline r2(@nospecialize(x), n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# atomicmem zip getbang append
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

@noinline r1(@nospecialize(x), n::Int) = (m = AtomicMemory{Any}(undef, 1); (@atomic m[1] = x); (@atomic m[1]))
@noinline r2(@nospecialize(x), n::Int) = (r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)
@noinline r3(x::Any, n::Int) = get!(() -> x, Dict{Int,Any}(), n)
@noinline r4(@nospecialize(x), n::Int) = (v = Any[n]; append!(v, Any[x]); v[end])
@noinline sink(@nospecialize(x), n::Int)::Int = (a = x::Animal; legs(a) > 50 ? 3 + loud(a) : legs(a))
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# keyerr recres recstore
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

@noinline r1(x, n::Int) = (e = try; Dict{Any,Int}()[Bad(x)]; catch err; err; end; ((e::KeyError).key::Bad).v)
@noinline r2(@nospecialize(x), n::Int) = deepr(x, 2)
@noinline r3(x::Any, n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# convert zip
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

@noinline r1(@nospecialize(x), n::Int) = Conv(convert(Animal, Bad(x))).a
@noinline r2(x::Any, n::Int) = (r = nothing; for (i, y) in zip(1:2, Any[n, x]); r = y; end; r)
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Cat(n, 1.0); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# notify foldl recstore opaque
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

@noinline r1(@nospecialize(x), n::Int) = (r = Slot(1, 1); c = Condition(); t = @async (r.a = wait(c)); yield(); notify(c, x); wait(t); r.a)
@noinline r2(x, n::Int) = foldl((a, b) -> b, Any[n, x]; init = nothing)
@noinline r3(@nospecialize(x), n::Int) = (s = Slot(1, 2); deep(s, x, 3); s.b)
@noinline r4(@nospecialize(x), n::Int) = (f = Base.Experimental.@opaque (y::Any) -> y; f(x))
@noinline sink(@nospecialize(x), n::Int)::Int = loud(x::Animal)
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# channel0 view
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

@noinline r1(x, n::Int) = (c = Channel{Any}(0); t = @async put!(c, HOLD[]); HOLD[] = x; take!(c))
@noinline r2(x, n::Int) = view(Any[n, x], 2:2)[1]
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = (n > 5 ? Dog(n) : Pet((n, n))); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# foldr weak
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

@noinline r1(x, n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline r2(x::Any, n::Int) = (s = Slot(x, 1); w = WeakRef(s); GC.@preserve s (w.value::Slot).a)
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = Cat(1.5, 3.0); x = r1(x, n); x = r2(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# getdef modify immdict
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

@noinline r1(@nospecialize(x), n::Int) = get(Dict{Int,Any}(), n, x)
@noinline r2(@nospecialize(x), n::Int) = (s = Atom(Bad(x)); (@atomic s.a (((o, y) -> (o::Bad).v)) n); (@atomic s.a))
@noinline r3(@nospecialize(x), n::Int) = (d = Base.ImmutableDict{Symbol,Any}(:a, n); Base.ImmutableDict{Symbol,Any}(d, :b, x)[:b])
@noinline sink(@nospecialize(x), n::Int)::Int = (HOLD[] = (x, n); both((HOLD[]::Tuple)[1]))
run_(n::Int)::Int = (x = forget(Pet(Int16(n))); x = r1(x, n); x = r2(x, n); x = r3(x, n); sink(x, n))
run(args::Vector{String}) = println(Core.stdout, run_(length(args)))
end
# foldr memcopy copyset channel0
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

@noinline r1(x, n::Int) = mapreduce(y -> (y,), (a, b) -> b, Any[n, x])[1]
@noinline r2(@nospecialize(x), n::Int) = (m = Memory{Any}(undef, 2); m[1] = x; copy(m)[1])
@noinline r3(@nospecialize(x), n::Int) = (w = Vector{Animal}(undef, 1); copyto!(w, Any[x]); w[1])
@noinline r4(@nospecialize(x), n::Int) = (c = Channel{Any}(0); t = @async put!(c, HOLD[]); HOLD[] = x; take!(c))
@noinline sink(@nospecialize(x), n::Int)::Int = (s = 0; for a in Animal[x::Animal, Dog(n)]; s += loud(a) + legs(a); end; s)
run_(n::Int)::Int = (x = Pet(n); x = r1(x, n); x = r2(x, n); x = r3(x, n); x = r4(x, n); sink(x, n))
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
