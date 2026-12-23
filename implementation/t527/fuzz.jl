# t527 (E-911): random declared types V and asserted types T over members, sets, tuples, vectors and type values. `r.x::T`, an `invoke` at T and
# a new tuple's elements are compiled before random memberships, then compared with new code. The reader branches on the value's type, so a type
# inferred too narrow changes the answer.      fuzz.jl <first seed> <last seed>
using TraitWorld, Random
mutable struct Hx{V}; x::V; end
function prog(seed)
    rng = Xoshiro(seed); M = Core.eval(Main, :(module $(gensym(:F)); using TraitWorld; import Main: Hx; import Core: All; end))
    Core.eval(M, quote
        @trait Q; @trait R; @trait P{T}
        abstract type Ab end
        struct A; v::Int; end; struct B; v::Float64; end; struct C; v::Int; end; struct D <: Ab; v::Float64; end; struct E <: Ab; v::Int; end; struct W{T}; v::T; end
        rd(y) = y isa A ? (1, y.v) : y isa B ? (2, y.v) : y isa C ? (3, y.v) : y isa D ? (4, y.v) : y isa E ? (5, y.v) : y isa W{Int} ? (6, y.v) : y isa W{Float64} ? (7, y.v) : y === nothing ? 0 :
            y isa Tuple ? (8, map(rd, y)...) : y isa Vector ? (9, eltype(y), length(y) > 0 ? rd(y[1]) : -1) : y isa Type ? (10, y === A, y === B, y === C) : (11,)
    end)
    leaves = [:A, :B, :C, :D, :E, :(W{Int}), :(W{Float64}), :Nothing]
    val(l) = l === :Nothing ? :nothing : l in (:A, :C, :E, :(W{Int})) ? :($l($(rand(rng, 1:9)))) : :($l($(rand(rng, 1:9) + 0.5)))
    # a declared type and a value of it
    function V(d)
        k = d == 0 ? 1 : rand(rng, 1:(d == 2 ? 7 : 6))
        k <= 3 && (ls = unique(rand(rng, leaves, rand(rng, 1:4))); return :(Union{$(ls...)}), val(rand(rng, ls)))
        k == 4 && ((a, x) = V(d - 1); (b, y) = V(d - 1); return :(Tuple{$a,$b}), :(($x, $y)))
        k == 5 && ((a, x) = V(0); return :(Tuple{Vararg{$a}}), :(($x, $x)))
        k == 6 && (ls = unique(rand(rng, leaves[1:5], 3)); l = rand(rng, ls); return rand(rng, Bool) ? :(Vector{<:Union{$(ls...)}}) : :(Union{$([:(Vector{$x}) for x in ls]...)}), :($l[$(val(l))]))
        ls = unique(rand(rng, leaves[1:5], 3)); return :(Union{$([:(Type{$x}) for x in ls]...)}), rand(rng, ls)
    end
    set() = rand(rng, Any[:Q, :Q, :R, :P, :(P{Int}), :(All{Q,R}), :(Union{Q,Nothing}), :(Union{R,A}), :(Union{Q,R}), :Ab])
    # an asserted type with the declared type's shape, or a set
    function T(v)
        rand(rng) < 0.05 && return :Any
        h = v isa Expr && v.head === :curly ? v.args[1] : v
        h === :Tuple && return (a = v.args[2:end]; a[1] isa Expr && a[1].args[1] === :Vararg ? (rand(rng, Bool) ? :(Tuple{Vararg{$(set())}}) : :(Tuple{$(set()),$(set())})) : :(Tuple{$(map(T, a)...)}))
        s = string(v)
        occursin("Type{", s) && return rand(rng, Bool) ? :(Type{<:$(set())}) : :(Type{S} where {S<:$(set())})
        occursin("Vector{", s) && return rand(rng, Bool) ? :(Vector{<:$(set())}) : :(Vector{S} where {S<:$(set())})
        return set()
    end
    (v, x) = V(2); t = T(v); x = try Core.eval(M, :(Hx{$v}($x))) catch; return 0, String[] end
    srcs = [:(r -> rd(r.x::$t)), :(r -> (y = r.x; y::$t; rd(y))), :(r -> rd((r.x, 1)::Tuple{$t,Int})), :(r -> invoke(rdt, Tuple{$t}, r.x)), :(r -> (y = r.x; y isa $t ? rd(y) : (0, rd(y)))),
            :(r -> (global gl = r.x; rd(gl))), :(r -> rd(setglobal!(@__MODULE__, :gl, r.x))), :(r -> rd($(Expr(:new, :Ho, :(r.x))).x)), :(r -> rdu(r.x))]
    Core.eval(M, quote
        rdt(x::$t) = rd(x); rdu(x::$t) = rd(x); rdu(x) = (0, rd(x)); mutable struct Ho; const x::$t; end
    end)
    gok = try Core.eval(M, :(global gl::$t)); true catch; false end; gok || (srcs = srcs[[1:5; 8:9]])
    ask(f) = try Base.invokelatest(f, x) catch e; nameof(typeof(e)) end
    # some memberships before, some after
    decls = Any[:(@implement $s $m) for s in (:Q, :R, :(P{Int})) for m in (:A, :B, :C, :D, :E)]; push!(decls, :(@implement Q W{T} where {T}), :(@implement P{T} W{T} where {T}), :(@implement R W{T} where {T<:Union{AbstractFloat,Char}}), :(@implement Q R))
    shuffle!(rng, decls); n0 = rand(rng, 0:5)
    foreach(d -> (try Core.eval(M, d) catch end), decls[1:n0])
    fs = [Core.eval(M, s) for s in srcs]; foreach(ask, fs); bad = String[]; asked = 0; i = n0
    for step in 1:3
        k = rand(rng, 1:4)
        for d in decls[min(i + 1, end):min(i + k, end)]; try Core.eval(M, d) catch; end; end; i = min(i + k, length(decls))
        for (f, s) in zip(fs, srcs)
            o = ask(f); w = ask(Core.eval(M, s)); asked += 1
            isequal(o, w) || push!(bad, "step $step: $(Base.remove_linenums!(copy(s))) at $v = $(x.x): $o, wanted $w")
        end
    end
    return asked, bad
end
let lo = parse(Int, ARGS[1]), hi = parse(Int, ARGS[2]), n = 0, wrong = 0
    for s in lo:hi
        print(stderr, s, " "); (a, bad) = Base.invokelatest(prog, s); n += a; isempty(bad) || (wrong += 1; println("seed $s WRONG ", length(bad), ": ", replace(first(bad), "\n" => " ", r"  +" => " "))); flush(stdout)
    end
    println("seeds ", hi - lo + 1, ", asked ", n, ", wrong seeds ", wrong)
end
