# the same with a method inserted in plain Julia: the caller of the wider method ends at an insertion of a vararg one
abstract type A end; struct J <: A end; struct K <: A end
f(::A) = 1; w(r::Ref{A}) = f(r[]); w(Ref{A}(K())); f(::J, xs...) = 2; println(w(Ref{A}(J())))
