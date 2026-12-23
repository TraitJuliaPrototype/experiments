# a fully typed package that takes callbacks, and programs that use it, one entry per way a member comes to a place
module Relax
using TraitWorld
@warn_not_fully_typed @trait_module
export Shape, area, name, relax, Hooks, addhook!, runhooks, total, biggest, build
@trait Shape begin
    area(s::Shape)::Float64
    name(s::Shape)::String
end
"iterate `f` from `x`, `n` times"
function relax(f::Callable{Tuple{Float64},Float64}, x::Float64, n::Int)::Float64
    for _ in 1:n; x = f(x); end
    return x
end
struct Hooks; fs::Vector{Callable{Tuple{Float64},Float64}}; end
Hooks() = Hooks(Callable{Tuple{Float64},Float64}[])
addhook!(h::Hooks, f::Callable{Tuple{Float64},Float64})::Hooks = (push!(h.fs, f); h)
function runhooks(h::Hooks, x::Float64)::Float64
    for f in h.fs; x = f(x); end
    return x
end
function total(v::Vector{Shape})::Float64
    s = 0.0
    for x in v; s += area(x); end
    return s
end
function biggest(v::Vector{Shape})::Shape
    b = v[1]
    for x in v; area(x) > area(b) && (b = x); end
    return b
end
build(f::Callable{Tuple{Int},Shape}, n::Int)::Vector{Shape} = Shape[f(i) for i in 1:n]
end
using .Relax
struct Circle; r::Float64; end
struct Box2; a::Float64; b::Float64; end
struct Named{T}; x::T; tag::String; end
@implement Shape Circle begin area(c) = 3.0 * c.r^2; name(c) = "circle" end
@implement Shape Box2 begin area(c) = c.a * c.b; name(c) = "box" end
@implement Shape Named{T} where {T<:Real} begin area(c) = Float64(c.x); name(c) = c.tag end
half(x::Float64)::Float64 = x / 2
direct(k::Float64) = relax(half, 8.0, 3)
closure(k::Float64) = relax(x -> x / k, 8.0, 3)
function later(k::Float64)
    h = Hooks(); addhook!(h, half); addhook!(h, x -> x + k); return runhooks(h, 1.0)
end
places(k::Float64) = (v = Shape[Circle(k), Box2(k, 2.0)]; push!(v, Named(3, "n")); total(v))
returned(k::Float64) = (v = Shape[Circle(k), Box2(k, 2.0)]; name(biggest(v)))
made(k::Float64) = total(build(i -> i > 1 ? Circle(k) : Named(k, "z"), 3))
computed(n::Int) = (T = n > 1 ? Int : Float32; total(Shape[Named(one(T), "t")]))            # a type computed when it runs
wraps(n::Int) = (x = n > 1 ? Named(1, "a") : Named(1.0, "b"); total(Shape[x]))
through_any(n::Int) = (d = Dict{String,Any}("a" => Circle(1.0), "n" => 1); total(Shape[d["a"]]))
through_dict(n::Int) = (d = Dict{String,Shape}("a" => Circle(1.0), "b" => Box2(1.0, 1.0)); area(d["a"]))
prints(n::Int) = (v = Shape[Circle(1.0), Box2(1.0, 1.0)]; println(Core.stdout, name(v[n]), " ", area(v[n])))
const CASES = Any[(direct, 2.0), (closure, 2.0), (later, 2.0), (places, 2.0), (returned, 2.0), (made, 2.0), (computed, 2), (wraps, 2), (through_any, 1), (through_dict, 1), (prints, 1)]
