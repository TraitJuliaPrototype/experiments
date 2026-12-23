# m510 (E-885): the other type tests of compiled code that rest on "no membership holds", at a value of a union or of a set:
# codegen's `isa` and `===` (finding 528, fixed here), the narrowing of a `typeassert` (finding 527, open).      tests.jl
# Each function is compiled where I2 and M are in no set, and asked again after `Q I2` and `Q M`.
using TraitWorld
@trait Q; struct I1; v::Int; end; struct I2; v::Float64; end; struct I3; v::Int; end; mutable struct M; x; end
@implement Q I1
const RT = Base.RefValue{Any}((I2(2.5), 1)); const RU = Ref{Union{I1,I2}}(I2(2.5)); const m = M(1)
@noinline i1() = (y = RT[]::Tuple{Union{I1,I2},Int}; y isa Tuple{Q,Int} ? y[1].v : -1)
@noinline i2() = (RU[], 1) isa Tuple{Q,Int}
@noinline i3(@nospecialize(x::Q), b) = (u = b ? x : I3(3); u isa Union{I2,I3} ? u.v : -1)
@noinline i4(y::Union{I1,I2}) = y isa Q ? y.v : -1
@noinline e1(r::Base.RefValue{Any}, y::Vector{M}) = (r[]::Q) === y[1]
@noinline e2(@nospecialize(x::Q), y::Vector{M}) = x === y[1]
@noinline e3(@nospecialize(x::Q), y::Vector{Union{M,Nothing}}) = x === y[1]
@noinline a1(@nospecialize(x::Q), b) = (u = b ? x::Union{I1,I2} : I1(0); u isa I2 ? 2 : u isa I1 ? 1 : 0)
@noinline a2(@nospecialize(x::Q), n) = (u = I1(5); for i in 1:n; u = x::Union{I1,I2}; end; u.v)
@noinline a3(y::Union{I1,I2}) = (y::Q; y.v)
ask(f, a...) = try Base.invokelatest(f, a...) catch e; nameof(typeof(e)) end
const ASK = [ # name, function, its arguments before, after, the answer wanted after
    ("isa tuple of a union", i1, (), (), 2.5), ("isa tuple of a union, made here", i2, (), (), true), ("isa a union, of a set", i3, (I1(1), true), (I2(2.5), true), 2.5),
    ("isa a set, of a union", i4, (I2(2.5),), (I2(2.5),), 2.5), ("=== at a set", e1, (Base.RefValue{Any}(I1(1)), [m]), (Base.RefValue{Any}(m), [m]), true),
    ("=== of an argument", e2, (I1(1), [m]), (m, [m]), true), ("=== with a union", e3, (I1(1), Union{M,Nothing}[m]), (m, Union{M,Nothing}[m]), true),
    ("typeassert a union, of a set", a1, (I1(1), true), (I2(2.5), true), 2), ("typeassert in a loop", a2, (I1(1), 3), (I2(2.5), 3), 2.5), ("typeassert a set, of a union", a3, (I2(2.5),), (I2(2.5),), 2.5)]
for (_, f, a, _, _) in ASK; ask(f, a...); ask(f, a...); end
@implement Q I2
@implement Q M
for (n, f, _, a, w) in ASK; r = ask(f, a...); println(rpad(n, 36), r === w ? "right" : "WRONG: $r, wanted $w"); end
