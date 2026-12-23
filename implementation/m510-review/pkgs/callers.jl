# the callers: each asks whether Bx{HT}, or Bx{Bx{HT}}, is in Q, in one of the ways; compiled when the image is written
const BOX = Ref{Any}(2.0)
g(x::Q) = 1; g(x) = 2; gq(x::Bx) = 1; gq(x::Int) = 3
h(::Type{T}, y::Fi{T}) where {T} = 1; hv(::Type{T}, y::Vector{Fi{T}}) where {T} = 1
const T1 = Bx{HT}; const T2 = Bx{Bx{HT}}
sub1() = T1 <: Q; sub2() = T2 <: Q; isa1() = T1(1) isa Q; isa2() = T2(1) isa Union{Q,Int}
app1() = Fi{T1}; app2() = Vector{Fi{T2}}; fld1() = Fw{T1}; m1() = g(T1(1)); m2() = g(T2(1))
q1() = (BOX[] = T1(1); gq(BOX[]::Q)); q2() = (BOX[] = T2(1); gq(BOX[]::Q))
h1() = h(T1, BOX[]); h2() = hv(T2, BOX[])
const FS = (sub1, isa1, app1, fld1, m1, q1, h1, sub2, isa2, app2, m2, q2, h2)
for f in FS; precompile(f, ()); end
for f in (h1, h2, app1, app2, fld1, q1, q2); try f() catch; end; end
BOX[] = 2.0
