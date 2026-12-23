# Finding 627 in plain code: an application at a value of one of two types, one of which the bound refuses. It must raise.
struct Pl{T<:Integer} end; const BP = Ref(true); pl(x) = (y = BP[] ? x : 1; Pl{typeof(y)})
println(VERSION, " ", try pl("s") catch e; "raises" end)
