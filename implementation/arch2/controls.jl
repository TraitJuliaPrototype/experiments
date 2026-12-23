# The causes of false refusals, each in the smallest code that shows it, beside the same code with the one thing changed. No round of a piece: nothing of a
# port is here. Every line `x …` holds at every type its signature admits.    SETTING=on julia controls.jl
include("controls-row.jl")
A = "1 own struct as declared result"
S = "struct W{K}; v::K; end\n"
row(A, "declared", S * "mk(x::K)::W{K} where {K} = W{K}(x)")
row(A, "not declared", S * "mk(x::K) where {K} = W{K}(x)")
row(A, "by @declare", S * "@declare mk(x::K)::W{K} where {K}\nmk(x::K) where {K} = W{K}(x)")
row(A, "declared, no variable", "struct W; v::Int; end\nmk(x::Int)::W = W(x)")
row(A, "declared, another's struct (Pair)", "mk(x::K)::Pair{K, K} where {K} = Pair{K, K}(x, x)")
row(A, "a bounded variable", "struct W{K <: Arithmetic}; v::K; end\nmk(x::K)::W{K} where {K <: Arithmetic} = W{K}(x)")
row(A, "returned by a call of the module's own", S * "mk0(x::K) where {K} = W{K}(x)\nmk(x::K)::W{K} where {K} = mk0(x)")
A = "2 own method of Base's function at an own type"
S = "struct It{K}; v::K; end\n"
row(A, "iterate, called", S * "Base.iterate(a::It{K}) where {K} = (a.v, 1)\nf(a::It{K}) where {K} = iterate(a)")
row(A, "the module's own function in its place", S * "it(a::It{K}) where {K} = (a.v, 1)\nf(a::It{K}) where {K} = it(a)")
row(A, "iterate, its result declared", S * "Base.iterate(a::It{K})::Union{Nothing, Tuple{K, Int}} where {K} = (a.v, 1)\nf(a::It{K}) where {K} = iterate(a)")
row(A, "copy", S * "Base.copy(a::It{K}) where {K} = It{K}(a.v)\nf(a::It{K}) where {K} = copy(a)")
row(A, "length (Base declares nothing for it either)", S * "Base.length(a::It{K}) where {K} = 1\nf(a::It{K}) where {K} = length(a)")
row(A, "the type without a variable", "struct It; v::Int; end\nBase.iterate(a::It) = (a.v, 1)\nf(a::It) = iterate(a)")
A = "3 taken apart by position"
row(A, "a pair destructured", "f(p::Pair{K, V}) where {K, V} = ((k, v) = p; k)")
row(A, "a pair's fields", "f(p::Pair{K, V}) where {K, V} = p.first")
row(A, "a tuple destructured", "f(p::Tuple{K, V}) where {K, V} = ((k, v) = p; k)")
row(A, "a tuple indexed", "f(p::Tuple{K, V}) where {K, V} = p[1]")
row(A, "getfield at a constant", "f(p::Tuple{K, V}) where {K, V} = getfield(p, 1)")
A = "4 an own function handed on"
S = "ap(f::Callable{Tuple{K}, Bool}, x::K) where {K} = f(x)\nyes(x::K)::Bool where {K} = true\n"
row(A, "own function to an own method", S * "g(x::K) where {K} = ap(yes, x)")
row(A, "own closure to an own method", S * "g(x::K) where {K} = ap(y -> true, x)")
row(A, "boxed first, once", S * "g(x::K) where {K} = ap(Dynamic{Callable{Tuple{K}, Bool}}(yes), x)")
row(A, "Julia's function (isequal at one type)", "ap(f::Callable{Tuple{K, K}, Bool}, x::K) where {K} = f(x, x)\ng(x::K) where {K} = ap(isequal, x)")
row(A, "own function to Base's `any`", S * "g(x::Vector{K}) where {K} = any(yes, x)")
row(A, "own function to Base's `any`, Vector{Int}", S * "g(x::Vector{Int}) = any(yes, x)")
A = "5 a bound that is an intersection, at its box"
row(A, "All{Arithmetic, Comparable}", "f(a::V, b::V) where {V <: All{Arithmetic, Comparable}} = a - b\ng(a::V, b::V) where {V <: All{Arithmetic, Comparable}} = f(a, b)")
row(A, "a trait under both", "@trait Cnt <: (Arithmetic, Comparable) begin end\nf(a::V, b::V) where {V <: Cnt} = a - b\ng(a::V, b::V) where {V <: Cnt} = f(a, b)")
A = "6 a family as a member of the module's own trait"
row(A, "Vector{X} where X <: the trait", "@trait Va begin val(x::Va)::Int end\n@implement Va Int begin val(x) = x end\n@implement Va Vector{X} where {X <: Va} begin val(x) = (n = 0; for i in 1:length(x); n += val(x[i]); end; n) end")
row(A, "an own struct with boxes", "@trait Va begin val(x::Va)::Int end\n@implement Va Int begin val(x) = x end\nstruct L; xs::Vector{Dynamic{Va}}; end\n@implement Va L begin val(x) = (n = 0; for i in 1:length(x.xs); n += val(x.xs[i]); end; n) end")
A = "7 the module's own trait at a box"
T = "@trait Vb begin val(x::Vb)::Int; end\n"
row(A, "two members, a method at the box", T * "@implement Vb Int begin val(x) = x end\n@implement Vb Bool begin val(x) = 1 end\nf(x::Vb) = val(x)")
row(A, "five members", T * join("@implement Vb $X begin val(x) = 1 end\n" for X in ("Int", "Bool", "Int8", "Int16", "Int32")) * "f(x::Vb) = val(x)")
row(A, "five members, a variable in the trait", "@trait Vb{F <: FloatLike} begin val(x::Vb{F})::F; end\n" * join("@implement Vb{Float64} $X begin val(x) = 1.0 end\n" for X in ("Int", "Bool", "Int8", "Int16", "Int32")) * "f(x::Vb{F}) where {F <: FloatLike} = val(x)")
row(A, "the same, the trait in another module", "using ..PreVb\nf(x::Vb{F}) where {F <: FloatLike} = val(x)"; pre = "module PreVb\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Vb, val\n@trait Vb{F <: FloatLike} begin val(x::Vb{F})::F; end\n" * join("@implement Vb{Float64} $X begin val(x) = 1.0 end\n" for X in ("Int", "Bool", "Int8", "Int16", "Int32")) * "end")
row(A, "a recursive value", T * "@implement Vb Int begin val(x) = x end\nstruct N; x::Dynamic{Vb}; end\n@implement Vb N begin val(x) = val(x.x) end\nf(x::Vb) = val(x)")
A = "8 a Callable's result named by a variable"
row(A, "bounded: F <: FloatLike", "g(f::Callable{Tuple{X}, F}, x::X) where {X, F <: FloatLike} = f(x)")
row(A, "unbounded", "g(f::Callable{Tuple{X}, F}, x::X) where {X, F} = f(x)")
row(A, "Float64", "g(f::Callable{Tuple{X}, Float64}, x::X) where {X} = f(x)")
row(A, "bounded, then used", "g(f::Callable{Tuple{X}, F}, x::X) where {X, F <: FloatLike} = f(x) + f(x)")
A = "9 two arguments tied by an associated type"
P = "module PreD\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Dt, asf\n@trait Dt{F <: FloatLike} begin asf(x::Dt{F})::F; end\n@implement Dt{Float64} Int begin asf(x) = Float64(x) end\n@implement Dt{Float64} Float64 begin asf(x) = x end\nend"
row(A, "at a value: a(x::T, m::F), T <: Dt{F}", "using ..PreD\na(x::T, m::F) where {F <: FloatLike, T <: Dt{F}} = asf(x) - m\nb(x::T, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)"; pre = P)
row(A, "in a Vector", "using ..PreD\na(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "in a box of Iterable", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)")
row(A, "in a box of Iterable, no tie", "using ..PreD\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt} = a(x, m)")
row(A, "in a Vector, by keyword", "using ..PreD\na(x::Vector{T}, m::F; k::Bool = true) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m; k = false)")
row(A, "in a Vector, by keyword, no tie", "using ..PreD\na(x::Vector{T}, m::F; k::Bool = true) where {F <: FloatLike, T <: Dt} = m\nb(x::Vector{T}, m::F) where {F <: FloatLike, T <: Dt} = a(x, m; k = false)")
A = "10 a declared result that is a trait"
row(A, "Int(n), n::IntegerLike from a declared function", "@declare n(x::Any)::IntegerLike\nf(x::K) where {K} = Int(PreN.n(x))"; pre = "module PreN\nusing TraitWorld\n@declare n(x::Any)::IntegerLike\nn(x::Any) = 3\nend")
row(A, "the same", "import ..PreN\nf(x::K) where {K} = Int(PreN.n(x))")
row(A, "at an argument known by the trait", "f(x::N) where {N <: IntegerLike} = Int(x)")
