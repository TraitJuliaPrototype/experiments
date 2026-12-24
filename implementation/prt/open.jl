# Values the build knows only as `Any`, a program's own `show` and properties (criteria 1 and 6): `CASES=open.jl`
module Cases
struct Pt; x::Float64; y::Int; end
struct Own; n::Int; end
Base.show(io::IO, o::Own) = print(io, get(io, :compact, false) ? "O" : "Own#", o.n, haskey(io, :unit) ? " " * get(io, :unit, "?") : "")
struct Asks; n::Int; end
Base.show(io::IO, o::Asks) = print(io, get(io, :digits, 3) + o.n)
struct Tree; name::String; kids::Vector{Tree}; end
mutable struct Loop; self::Union{Loop,Nothing}; n::Int; end
struct Gen{T}; x::T; end
const VALUES = Dict{String,Function}()
const NAMES = String[]
macro value(name, ex)
    f = Symbol("v_", name)
    esc(quote; $f() = $ex; VALUES[$(string(name))] = $f; push!(NAMES, $(string(name))); end)
end
@value own Own(1)
@value owns [Own(1), Own(2)]
@value asks Asks(1)
@value withunit [Gen(Own(1)), Gen(Own(2))]
@value tree Tree("a", [Tree("b", Tree[]), Tree("c", Tree[])])
@value loop (l = Loop(nothing, 1); l.self = l; l)
@value loopa (a = Any[1, 2]; push!(a, a); a)
@value gen Gen([1.0, 2.0])
@value gens Gen{Vector{Float64}}[]
@value union3 Union{Int,String,Float64}[1, "a", 2.5]
@value unionv Union{Missing,Vector{Int}}[missing, [1]]
@value anylong Any[k for k in 1:50]
@value anyvec Any[collect(1:30), 1.0:3.0, 1:3]
@value anyreal (; a = 1.5, b = Any[Float32(1.5), 0x01, big(3)][1:2])
@value anydict IdDict{Any,Any}(1 => 2.5)
@value anydict2 Dict{String,Any}("k" => [1, 2])
@value anymat Any[1 2.5; "abc" :s]
@value fn sin
@value mod Base
@value regex r"a+"
@value char 'a'
@value bigi big(2)^70
@value date v"1.2.3"
@value bytes codeunits("abc")
@value adjc [1.0 2.0]'
@value refs Ref([1, 2])
@value tuplev (([1, 2], "a"), (x = Any[1],))
@value err ArgumentError("bad")
@value uni ["é", "日本", "a\tb"]
@value cplxm [1.0+1im 2.0; 3.0 4.0im]
# known to the program by its declaration only: these name the type and leave out what is in it
@value x_type Pt
@value x_struct Any[Pt(1.0, 2)]
@value x_dict Any[Dict(1 => 2)]
@value x_nt Any[(; a = 1)]
@value x_mat Any[[1.0 2.0]]
@value x_f32v Any[Float32[1.5]]
@value x_own Any[Own(3)]
@value x_big Any[big(3)]
@value x_cplx Any[1.0 + 2im]
@value x_rat Any[1 // 2]
include("ways.jl")
end
