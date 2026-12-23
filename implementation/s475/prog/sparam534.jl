# finding 534: a static parameter read past the end by compiled code, in plain Julia v1.13.2 too: `T` is not determined by the call,
# `S` is given another object of memory (UndefRefError, a wrong type, a segfault). No trait, no library.
F(@nospecialize(x1::T), x2::Any, x3::S, xs::Int...) where {T<:Any, S<:T} = (2, (@isdefined(T) ? T : nothing), (@isdefined(S) ? S : nothing))
W(a, b, c, d) = F(a[], b[], c[], d[])
struct A2; end
println(VERSION)
for i in 1:3; println(W(Ref{Union{A2,Int}}(1), Ref{Any}([1]), Ref{Union{A2,Int}}(A2()), Ref{Any}(1))); end
