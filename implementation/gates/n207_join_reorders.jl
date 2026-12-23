# Gate (compiler §5.5; finding 495; the review of m368): a set that joins a set after two methods were made can put the
# one at the smaller set first; dispatch and a compiled caller follow the order now in force, as for methods made after it.
#     julia --project=<TraitWorld> n207_join_reorders.jl          fails on `next`, m368 (8a48c036c7) and their merge with m424
# project: TraitWorld
using TraitWorld, Test
@trait Q207; struct A207 end; struct B207 end; @implement Q207 B207
@trait Z207; struct M207 end; @implement Z207 M207
call(f, x...) = Base.invokelatest(f, x...)
a(x::Z207) = 1; a(x::Union{Q207,A207}) = 2
b(x::Union{Q207,A207}, y) = 2; b(x::Z207, y) = 1
e(x::Vector{<:Z207}) = 1; e(x::Vector{<:Union{Q207,A207}}) = 2
o(x::T) where {T<:Z207} = 1; o(x::T) where {T<:Union{Q207,A207}} = 2
w(x::Z207) = 1; w(x::Union{Q207,A207}) = 2; caller(x) = w(x); caller(M207())        # (an entry and a caller from before)
@implement Q207 Z207
@test call(a, M207()) == call(b, M207(), 1) == call(e, [M207()]) == call(o, M207()) == call(w, M207()) == call(caller, M207()) == 1
@test call(a, B207()) == 2
a2(x::Z207) = 1; a2(x::Union{Q207,A207}) = 2
@test call(a2, M207()) == 1
println("n207_join_reorders: OK")
