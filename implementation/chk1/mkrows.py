#!/usr/bin/env python3
# chk1: writes the corpus rows CB1 to CB… (../must-refuse/rows/cb*.jl), the twins of the rules this stage loosened: mkrows.py <directory> [readme]
# Each refuse row has a witness, a call that raises or returns outside what is declared. rowdevs.json: the rows the present check (the engine
# off) misses, from a run of the corpus.
import sys, os, json, re
no, ok = 'refuse', 'pass'; R = []
def r(way, expect, body, call, dep='', export='g', after=None): R.append((way, expect, body, call, dep, export, after))
CAL = ('using TraitWorld\n@enforce_fully_typed @trait_module\nexport solve, twice\nfunction solve(f::Callable{Tuple{Float64}, Float64}, x::Float64)::Float64\n    return f(x)\nend\n'
       'function twice(f::Callable{Tuple{T}, T}, x::T)::T where {T}\n    return f(f(x))\nend\n')
DT = ('using TraitWorld\n@enforce_fully_typed @trait_module\nexport Dt, asf\n@trait Dt{F <: FloatLike} <: Comparable begin asf(x::Dt{F})::F; end\n'
      '@implement Dt{Float64} Int64 begin asf(x) = Float64(x) end\n@implement Dt{Float64} Float64 begin asf(x) = x end\n@implement Dt{Float32} Float32 begin asf(x) = x end\n')
NN = 'using TraitWorld\n@declare n(x::Any)::IntegerLike\nn(x::Any) = 3\n'
PL = 'export h, two, of\nh(x) = x isa Int ? "a" : x\ntwo(f, x) = f(x)\nof(x::Int) = 1\n'
BD = ('using TraitWorld\n@warn_not_fully_typed @trait_module\nexport bad, good, Vb, vb\n@trait Vb begin\n    vb(x::Vb)::Int = nosuch(x)\nend\n@implement Vb Int64 begin end\n'
      'function bad(x::K)::K where {K}\n    return nosuch(x)\nend\nfunction good(x::K)::K where {K}\n    return x\nend\n')
SO = 'using TraitWorld\n@enforce_fully_typed @trait_module\nexport so\nfunction so(v::Vector{K})::Vector{K} where {K}\n    return sort(v)\nend\n'
DEPS = {'C': CAL, 'D': DT, 'N': NN, 'P': PL, 'B': BD, 'S': SO, 'F': 'export mk, mt, boom\nmk(x) = y -> y\nmt(x) = Base.inferencebarrier((y -> "a",))\nboom(x) = error("a")\n'}
V = 'g(A::Vector{K})::Bool where {K} = any(p, A)\n'
# --- a function handed to Julia's code at an open value
r("a function handed to `any` raises at some member", no, 'p(x::K)::Bool where {K} = x < x\n' + V, 'g([nothing])')
r("a function handed to `any` has no method at some member", no, 'p(x::Int)::Bool = true\n' + V, 'g(["a"])')
r("a function handed to `any`: its method at one member raises", no, 'p(x::K)::Bool where {K} = true\np(x::String)::Bool = nosuch(x)\n' + V, 'g(["a"])')
r("a function handed to `any` returns no `Bool` at one member", no, 'p(x::K) where {K} = false\np(x::Int) = 1\n' + V, 'g([1])')
r("a function handed to `map`, whose declaration does not name the elements' type", no, 'p(x::K)::K where {K <: Arithmetic} = x\ng(A::Vector{K})::Int where {K} = (map(p, A); 1)', 'g(["a"])')
r("a generated function handed to `any`", no, '@generated p(x::K) where {K} = K === Int ? :(nosuch(x)) : :(true)\n' + V, 'g([1])')
r("a function handed to `any` that asks its type's size", no, 'p(x::K)::Bool where {K} = isbitstype(K) ? nosuch(x) : true\n' + V, 'g([1])')
r("a closure handed to `map` whose result is not the declared one", no, 'g(A::Vector{K})::Vector{K} where {K} = map(x -> 1, A)', 'g(["a"])')
r("a closure over an open value kept in a global", no, 'const HK = Any[]\ng(x::K)::Int where {K} = (push!(HK, () -> nosuch(x)); 1)', 'g(1); N_{i}.HK[1]()')
r("a closure over an open value given to a task", no, 'g(x::K)::Task where {K} = Task(() -> nosuch(x))', 'g(1) |> schedule |> fetch')
r("a function that is no entry, handed to `any` at concrete types, raises", no, 'function p(x)\n    return nosuch(x)\nend\ng(A::Vector{Int})::Bool = any(p, A)', 'g([1])')
r("a method of the handed function added after the module's end, outside its declaration", no, 'p(x::K)::Bool where {K} = true\n' + V, 'g([1])', after='Core.eval(N_{i}, :(p(x::Int) = "a"))')
r("a method of another package's function added by a later package, for its own type", no, '@declare p(x::Any)::Bool\np(x::Any)::Bool = true\n' + V, 'g([N_{i}L.My(1)])', export='g, p',
  after='module N_{i}L\nusing TraitWorld, ..N_{i}\n@enforce_fully_typed @trait_module\nstruct My; x::Int; end\nN_{i}.p(x::My) = 1\nend')
# --- a function handed to a `Callable`
AP = 'ap(f::Callable{Tuple{K}, Bool}, x::K)::Bool where {K} = f(x)\n'
r("a function handed to an own `Callable` returns another type at one member", no, AP + 'yes(x::K) where {K} = true\nyes(x::Int) = 1\ng(x::K)::Bool where {K} = ap(yes, x)', 'g(1)')
r("a function handed to another package's `Callable` has no method at its argument", no, 'h(x::Int)::Float64 = 1.0\ng(x::Float64)::Float64 = solve(h, x)', 'g(1.0)', 'C')
r("a closure handed to another package's `Callable` returns another type", no, 'g(x::K)::K where {K} = twice(y -> 1, x)', 'g("a")', 'C')
r("a closure handed to another package's `Callable` raises", no, 'g(x::Float64)::Float64 = solve(y -> nosuch(y), x)', 'g(1.0)', 'C')
r("a callee calls its `Callable` at another type", no, 'g(f::Callable{Tuple{K}, Bool}, x::K)::Bool where {K} = f(1)', 'g(isempty, "a")')
r("a callee calls its `Callable` at a wider type", no, 'g(f::Callable{Tuple{Int}, Bool}, x::Union{Int, String})::Bool = f(x)', 'g(iseven, "a")')
# --- a trait's operation at a box, default bodies
VB = '@trait Vb begin\n    vb(x::Vb)::Int{B}\nend\n'
r("a default body raises at one member", no, VB.replace('{B}', ' = (x isa Int64 ? nosuch(x) : 1)') + '@implement Vb Int64 begin end\ng(x::Vb)::Int = vb(x)', 'g(1)')
r("a member's method breaks its contract, called at a box", no, VB.replace('{B}', '') + '@implement Vb Int64 begin vb(x) = 1 end\n@implement Vb Float64 begin vb(x) = nosuch(x) end\ng(x::Dynamic{Vb})::Int = vb(x)', 'g(Dynamic{N_{i}.Vb}(1.0))')
# --- a variable whose bound names another; branches of a test there
r("a variable whose bound names another: the tie is broken", no, 'a(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}} = m\ng(x::Vector{T}, m::G)::G where {F <: FloatLike, G <: FloatLike, T <: Dt{F}} = a(x, m)', 'g([1], 1.0f0)', 'D')
r("a variable whose bound names another: a test's branch raises", no, 'g(x::T)::Int where {F <: FloatLike, T <: Dt{F}} = x isa Int64 ? nosuch(x) : 1', 'g(1)', 'D')
r("a variable whose bound names another: a test's branch returns another type", no, 'g(x::T)::Int where {F <: FloatLike, T <: Dt{F}} = x isa Int64 ? "a" : 1', 'g(1)', 'D')
r("a variable whose bound names another: an assertion's result", no, 'g(x::T)::String where {F <: FloatLike, T <: Dt{F}} = (y = x::Int64; y)', 'g(1)', 'D')
r("a variable whose bound names another: a member's own method raises", no, 'a(x::T)::Int where {F <: FloatLike, T <: Dt{F}} = 1\na(x::Int64)::Int = nosuch(x)\ng(x::T)::Int where {F <: FloatLike, T <: Dt{F}} = a(x)', 'g(1)', 'D')
r("a method at a union of a variable's types: one member raises", no, 'a(x::T)::Int where {T} = 1\na(x::Union{Int, String})::Int = x isa Int ? 2 : nosuch(x)\ng(x::T)::Int where {T} = a(x)', 'g("a")')
# --- a written loop, an own method of Base's function
r("`iterate(v) === nothing`, the test turned", no, 'function g(v::Vector{K})::Union{Nothing, K} where {K}\n    y = iterate(v)\n    y === nothing || return nothing\n    return y[1]\nend', 'g(Int[])')
r("`iterate(v) === nothing`, and then an element that may be nothing", no, 'function g(v::Vector{K})::Int where {K}\n    y = iterate(v)\n    y === nothing && return 1\n    y[1] === nothing && return nosuch(y)\n    return 1\nend', 'g([nothing])')
WR = 'struct Wr{T}; v::Vector{T}; end\nexport Wr\nBase.copy(w::Wr{T}) where {T} = Wr{T}(copy(w.v))\n'
r("an own method of `copy`: at one instance another returns another type", no, WR + 'Base.copy(w::Wr{Int}) = 1\ng(w::Wr{T})::Wr{T} where {T} = copy(w)', 'g(N_{i}.Wr([1]))', export='g')
r("a pair taken apart, the wrong place returned", no, 'g(p::Pair{K, V})::V where {K, V} = ((a, b) = p; a)', 'g(1 => "a")')
r("a method at one member, undeclared, that returns another type there", no, 'a(x::Vector{T}) where {T} = x\na(x::Vector{Int}) = length(x) > 1 ? Int[] : Float64[]\ng(x::Vector{T})::Vector{T} where {T} = (y = a(x); y)', 'g([1]) isa Vector{Int} || error()')
r("a method at one type of two variables returns the other's", no, 'a(x::Vector{T}, y::Vector{S}) where {T, S} = Any[1]\na(x::Vector{Int}, y::Vector{Int}) = y\ng(x::Vector{T}, y::Vector{S})::Vector{T} where {T, S} = a(x, y)', 'g(["a"], [2.0])')
r("a method at a union of types beside one at a member of the union, which returns another type", no, 'a(x::Vector{T}) where {T} = 1\na(x::Vector{<:Union{Missing, Number}}) = 2\na(x::Vector{Missing}) = "a"\ng(x::Vector{T})::Int where {T} = a(x)', 'g([missing])')
r("`sort!` by an order that raises", no, 'p(x::K, y::K)::Bool where {K} = nosuch(x)\ng(A::Vector{K})::Vector{K} where {K} = sort!(A; lt = p)', 'g([1, 2])')
r("Z6's closure given to `sprint`, where the method it calls at one member raises", no, 'helper(x) = "any"\nhelper(x::Int) = nosuch(x)\ng(x::T)::String where {T} = sprint(io -> print(io, helper(x)))', 'g(1)')
# --- a value known by its trait only
r("a value known by its trait only: a function of the module's some members have", no, 'nosuch1(x::Int)::Int = x\ng(x::K)::Int where {K} = nosuch1(N_{i}N.n(x))', 'nosuch1(0x1)', 'N')
r("a value known by its trait only: a function of Julia's some members have", no, 'g(v::Vector{IntegerLike})::Int = (bswap(v[1]); 1)', 'g(IntegerLike[big(1)])')
r("a value known by its trait only, used as one member", no, 'g(r::HasLength)::Int = length(r)', 'g(big(1):big(2))')
# --- `@assume`
r("a plain assertion on an undeclared call is no assumption", no, 'g(x::K)::K where {K} = h(x)::K', 'g(1)', 'P')
r("`@assume` at an argument of no known type", no, 'g(v::Vector{Any})::Int = @assume of(v[1])::Int', 'g(Any["a"])', 'P')
r("`@assume` of a call given a function that raises", no, 'p(x::K)::Bool where {K} = nosuch(x)\ng(v::Vector{K})::Vector{Bool} where {K} = @assume map(p, v)::Vector{Bool}', 'g([1])')
r("`@assume` of a plain package's call given a function that raises", no, 'p(x::Int)::Bool = nosuch(x)\ng(x::Int)::Bool = @assume two(p, x)::Bool', 'g(1)', 'P')
r("`@assume` of the module's own function", no, 'o(x) = x isa Int ? "a" : x\ng(x::K)::K where {K} = @assume o(x)::K', 'g(1)')
r("`@assume` of a call that has a method at no type", no, 'g(x::K)::K where {K} = @assume Base.sum(x, x, x, x, x)::K', 'g(1)')
r("`@assume` where the result is used as another type", no, 'g(x::K)::String where {K} = @assume h(x)::K', 'g(2.0)', 'P')
# --- beside them, correct programs
r("a function handed to `sum` at an open value", ok, 'sq(x::F)::F where {F <: FloatLike} = x * x\ng(A::Vector{F})::F where {F <: FloatLike} = sum(sq, A)', 'g([1.0])')
r("a closure over an open value handed to `all`", ok, 'g(A::Vector{K}, k::K)::Bool where {K} = all(y -> y === k, A)', 'g([1], 1)')
r("a closure handed to another package's `Callable`", ok, 'g(x::K)::K where {K} = twice(y -> y, x)', 'g(1)', 'C')
r("a default body that calls the trait's operation", ok, '@trait Vb begin\n    vb(x::Vb)::Int\n    two(x::Vb)::Int = vb(x) + vb(x)\nend\n@implement Vb Int begin vb(x) = 1 end\ng(x::Dynamic{Vb})::Int = two(x)', 'g(Dynamic{N_{i}.Vb}(1))')
r("a variable whose bound names another, passed on", ok, 'a(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}} = m\ng(x::Vector{T}, m::F)::F where {F <: FloatLike, T <: Dt{F}} = a(x, m)', 'g([1], 1.0)', 'D')
r("a written loop over `iterate`", ok, 'function g(v::Vector{K})::Int where {K}\n    n = 0\n    y = iterate(v)\n    while y !== nothing\n        x, s = y\n        n += 1\n        y = iterate(v, s)\n    end\n    return n\nend', 'g([1])')
r("`T[]` and `T[x]`, for which Julia has a method at `Any`", ok, 'function g(v::Vector{T})::Vector{T} where {T}\n    out = T[]\n    for x in v\n        append!(out, T[x])\n    end\n    return out\nend', 'g([1])')
r("`sort` and `sort!` by an order that is given", ok, 'g(x::Vector{T}, f::Callable{Tuple{T, T}, Bool})::Vector{T} where {T} = sort!(sort(x; lt = f); lt = f)', 'g([1, 2], isless)')
r("`Int` of a length known by its trait only", ok, 'g(r::HasLength)::Int = Int(length(r))', 'g([1])')
r("`@assume` of a plain package's call at an open value", ok, 'g(x::K)::K where {K} = @assume h(x)::K', 'g(2.0)', 'P')
# --- what the first run of the mutants (mutants.sh) asked for
r("a default body raises at one member, called at a box", no, VB.replace('{B}', ' = (x isa Int64 ? nosuch(x) : 1)') + '@implement Vb Int64 begin end\ng(x::Dynamic{Vb})::Int = vb(x)', 'g(Dynamic{N_{i}.Vb}(1))')
r("a value known unequal to 1 may be 2", no, 'function g(v::Vector{F})::Int where {F <: FloatLike}\n    y = isempty(v) ? 2 : v[1]\n    y === 1 && return 1\n    y isa Int && return nosuch(y)\n    return 1\nend', 'g(Float64[])')
BX = 'struct Bx; v::Any; end\nexport Bx\n'
r("`@assume` at a field of type Any", no, BX + 'g(b::Bx)::Int = @assume of(b.v)::Int', 'g(N_{i}.Bx("a"))', 'P')
r("`@assume` at a field of type Any beside an open value", no, BX + 'g(b::Bx, x::K)::K where {K} = @assume Base.sum(x, b.v)::K', 'g(N_{i}.Bx("a"), 1)')
r("a function handed to `any`: the second of its methods raises", no, 'p(x::K)::Bool where {K} = nosuch(x)\np(x::String)::Bool = true\n' + V, 'g([1])')
r("an own method of `isless` that states no type of its second argument raises, run by `minimum`", no, 'struct My; x::Int; end\nexport My\nBase.isless(a::My, b) = nosuch(a)\ng(v::Vector{My})::My = minimum(v)', 'g([N_{i}.My(1), N_{i}.My(2)])')
r("a default body raises at one member, called by nobody in its package", no, VB.replace('{B}', ' = (x isa Int64 ? nosuch(x) : 1)') + '@implement Vb Int64 begin end', 'vb(1)', export='Vb, vb')
# --- found by the probes of ne9 and ne10 (probes.sh): a constant of a declared function, known past its declared type
r("a recursion of the module's own that ends, at its last constant, in a field's setting that raises", no, 'mutable struct Rc; n::Int; s::String; end\no(r::Rc, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, "one"); nothing) : o(r, s, n - 1)\ng(x::Int)::Int = (o(Rc(1, "a"), :n, 5); 0)', 'g(1)')
RC = 'mutable struct Rc; n::Int; s::String; end\n'; CALLRC = 'g(x::Int)::Int = (o(Rc(1, "a"), :n, 3); 0)'
r("the same, the function's result undeclared", no, RC + 'o(r::Rc, s::Symbol, n::Int) = n == 0 ? setproperty!(r, s, "one") : o(r, s, n - 1)\n' + CALLRC, 'g(1)')
r("the same, two functions that call each other", no, RC + 'o(r::Rc, s::Symbol, n::Int) = n == 0 ? setproperty!(r, s, "one") : q(r, s, n - 1)\nq(r::Rc, s::Symbol, n::Int) = o(r, s, n)\n' + CALLRC, 'g(1)')
# --- the repairs after the review: what code given to Julia's functions answers (655)
r("code given to `filter` answers an `Int` at some values, at concrete types", no, 'g(v::Vector{Int})::Vector{Int} = filter(x -> x > 1 ? true : 1, v)', 'g([1])')
r("code given to `any` answers an `Int`, at an open type", no, 'g(v::Vector{K})::Bool where {K} = any(x -> 1, v)', 'g(["a"])')
r("an exported function given to `count` answers a `String` at some values", no, 'p(x::Int) = x > 1 ? "a" : true\ng(v::Vector{Int})::Int = count(p, v)', 'g([1, 2])', export='g, p')
r("code given to `filter` compares what may be missing", no, 'g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(x -> x == 1, v)', 'g(Union{Missing, Int}[missing])')
r("code given to `sort` as `by` answers types that do not compare", no, 'g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? "a" : 1)', 'g([1, 2])')
r("code given to `sort` as `by` answers one of two types that compare", ok, 'g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? x : 0.5)', 'g([2, 1])')
r("code given to `filter` and `count` answers a `Bool` at every branch", ok, 'g(v::Vector{Int})::Int = count(x -> x > 1 ? true : x < 0, filter(x -> x > 1 ? isodd(x) : true, v))', 'g([2, 1])')
# --- the identity of a constant whose type holds an open type (657)
TG = 'struct Tag{T} end\nexport Tag\n'
r("`===` of two singletons whose types name two variables, which may be one type", no, TG + 'g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{R}() === Tag{T}() ? "a" + 1 : 1', 'g(1.0, 2.0)')
r("`===` of the types of two open values", no, 'g(x::T, y::R)::Int where {T, R <: FloatLike} = typeof(x) === typeof(y) ? "a" + 1 : 1', 'g(1.0, 2.0)')
r("two singletons whose types name two variables, both branches right", ok, TG + 'g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{R}() === Tag{T}() ? 2 : 1', 'g(1.0, 2.0) == 2 || error()')
# --- `@assume` (658)
r("`@assume` hands a closure that raises to a plain package's function, at an open type", no, 'g(x::K)::Int where {K} = @assume two(y -> nosuch(y), x)::Int', 'g(1)', 'P')
r("`@assume` of a call that raises at every type, at an open type", no, 'g(x::K)::Int where {K} = @assume error(x)::Int', 'g(1)')
r("`@assume` inside a generated function", no, '@generated function g(x::Int)::Int\n    return :(@assume mt(x)::Int)\nend', 'g(1)', 'F')
r("`@assume` of a function inside the result", no, 'g(x::Int)::Int = (@assume mt(x)::Tuple{Callable{Tuple{Int}, Int}})[1](x)', 'g(1)', 'F')
r("`@assume` of a function: a value that holds each call to its signature", ok, 'g(x::Int)::Int = (@assume mk(x)::Callable{Tuple{Int}, Int})(x)', 'g(1) == 1 || error()', 'F')
# --- a method that Julia's code calls and that is not there (656)
NO = 'struct No; x::Int; end\nexport No\n'
r("`sort` of the module's own type, which has no `isless`", no, NO + 'g(v::Vector{No})::Vector{No} = sort(v)', 'g([N_{i}.No(2), N_{i}.No(1)])')
r("the same through the module's own function of any type", no, NO + 'so(v::Vector{K})::Vector{K} where {K} = sort(v)\ng(v::Vector{No})::Vector{No} = so(v)', 'g([N_{i}.No(2), N_{i}.No(1)])')
r("the same through another package's function of any type, whose check passed", no, NO + 'g(v::Vector{No})::Vector{No} = so(v)', 'g([N_{i}.No(2), N_{i}.No(1)])', 'S')
r("the same, the type has an `isless`", ok, NO + 'Base.isless(a::No, b::No)::Bool = a.x < b.x\ng(v::Vector{No})::Vector{No} = so(v)', 'g([N_{i}.No(2), N_{i}.No(1)])', 'S')
r("`sort` of an open type, whose report names `isless`", ok, 'g(v::Vector{K})::Vector{K} where {K} = sort(v)', 'g([2, 1])')
# --- a declaration of a package whose check failed (636)
r("a declared function of a package whose check failed, at an open type", no, 'g(x::K)::K where {K} = bad(x)', 'g(1)', 'B')
r("an operation of a trait whose package's check failed, at its box", no, 'g(x::T)::Int where {T <: Vb} = vb(x)', 'g(1)', 'B')
# --- a result declared by a trait or by `Self` (659)
r("a default body returns another type than `Self`", no, '@trait Vb begin\n    vb(x::Self)::Self = 1\nend\n@implement Vb String begin end\n@implement Vb Int64 begin end', 'vb("a") isa String || error()', export='Vb, vb')
r("a default body returns no member of its declared trait", no, '@trait Vb begin\n    vb(x::Vb)::Vb = nothing\nend\n@implement Vb String begin end', 'vb("a")', export='Vb, vb')
r("an entry returns no member of its declared trait", no, '@trait Vb begin\n    vb(x::Vb)::Int = 1\nend\n@implement Vb Int64 begin end\ng(x::Int)::Vb = nothing', 'g(1)', export='Vb, vb, g')
r("a default body returns `Self`, an entry a member of its declared trait", ok, '@trait Vb begin\n    vb(x::Self)::Self = x\nend\n@implement Vb Int64 begin end\ng(x::Int)::Vb = vb(x)', 'g(1)', export='Vb, vb, g')
r("`@assume` of a plain package's function that raises at every type, at an open type", no, 'g(x::K)::Int where {K} = @assume boom(x)::Int', 'g(1)', 'F')
r("`sum` of the module's own type with a parameter, which has no `+` at any", no, 'struct El{A}; x::A; end\nexport El\ng(v::Vector{El{K}})::El{K} where {K} = sum(v)', 'g([N_{i}.El(1), N_{i}.El(2)])')
r("a `Dict` and a `Set` of the module's own type, whose code names fields of other types", ok, NO + 'g(x::No)::Int = length(Dict(1 => x)) + length(Set([x]))', 'g(N_{i}.No(2)) == 2 || error()')
r("`sortperm` of the module's own type with a parameter, which has an `isless`; a branch for integers is not taken", ok, 'struct El{A}; x::A; end\nexport El\nBase.isless(a::El, b::El)::Bool = false\ng(v::Vector{El{K}})::Vector{Int} where {K} = sortperm(v)', 'g([N_{i}.El(1), N_{i}.El(2)]) == [1, 2] || error()')
def long(b):      # (a short form with a declared result and `where` is no definition: `function … end`)
    return '\n'.join((lambda m: f'function {m[1]}\n    return {m[2]}\nend' if m else l)(re.match(r'(?:Base\.)?(\w+\(.*?\)::[^=]+ where \{.*?\}) = (.*)$', l)) for l in b.split('\n'))
if __name__ == '__main__':
    d = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'rowdevs.json'); devs = json.load(open(d)) if os.path.exists(d) else {}
    for n, (way, expect, body, call, dep, export, after) in enumerate(R, 1):
        i = f'CB{n}'; sub = lambda s: s.replace('{i}', i)
        pre = f'module N_{i}{dep}\n{DEPS[dep]}end\n' if dep else ''
        w = way.replace('"', "'"); dv = f', deviation = "{devs[i]}"' if i in devs else ''
        af = f'\n after = raw"""\n{sub(after)}\n""",' if after else ''
        s = (f'# {i} (chk1): {way}\n(id = "{i}", way = "{w}", finding = "chk1", expect = :{expect}{dv},\n package = raw"""\n{pre}module N_{i}\nusing TraitWorld{", .." + "N_" + i + dep if dep else ""}\n'
             f'@enforce_fully_typed @trait_module\nexport {export}\n{sub(long(body)).rstrip()}\nend\n""",{af}\n check = (:holds, raw"""try N_{i}.{sub(call)}; true catch; false end"""))\n')
        open(f'{sys.argv[1]}/cb{n:02d}_{"refuse" if expect == no else "pass"}.jl', 'w').write(s)
        if len(sys.argv) > 2: print(f'| {i} | {way} | {expect}' + (f"; {devs[i]}'s expected failure (the present check)" if i in devs else '') + ' | stage chk1 (`../chk1`) |')
