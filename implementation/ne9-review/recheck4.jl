# the recheck of 4cdd2d5 (E-840): point 1: a call Julia's recursion limit leaves without an edge; Julia's own functions in a cycle.
A[] = ""
W = "w(t::Tuple{})::Int = 1\nw(t::Tuple{Int})::Int = 1\nw(t::Tuple{Int,Int})::Int = 1\nw(t::Tuple{Int,Int,Int})::Int = 1\n"
c("g-w-unused", :refuse, W * "p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("g-w-used", :refuse, W * "p(t::Tuple, n::Int)::Int = n <= 0 ? w(t) : p((t..., 1), n - 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("g-w-unused2", :refuse, W * "p(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : q((t..., 1), n - 1); 1)\nq(t::Tuple, n::Int)::Int = (p((t..., 1), n - 1); 1)\ne(x::Int)::Int = p((), x)", "e(9)")
c("g-nest-unused", :refuse, "w(t::Tuple{Int})::Int = 1\nw(t::Tuple{Tuple{Int}})::Int = 1\nw(t::Tuple{Tuple{Tuple{Int}}})::Int = 1\np(t::Tuple, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p((t,), n - 1); 1)\ne(x::Int)::Int = p((1,), x)", "e(9)")
c("g-val-unused", :refuse, "struct B{T}; x::T; end\nw(t::B{Int})::Int = 1\nw(t::B{B{Int}})::Int = 1\nw(t::B{B{B{Int}}})::Int = 1\np(t::B, n::Int)::Int = (n <= 0 ? (w(t); return 1) : p(B(t), n - 1); 1)\ne(x::Int)::Int = p(B(1), x)", "e(9)")
c("g-val-unused-ok", :any, "struct B{T}; x::T; end\np(t::B, n::Int)::Int = (n <= 0 ? (return 1) : p(B(t), n - 1); 1)\ne(x::Int)::Int = p(B(1), x)", "e(9)")
c("g-lit-unused", :refuse, "struct B{T}; x::T; end\np(t::B, s::Symbol, n::Int)::Int = (n <= 0 ? (s === :n && push!(Int[], \"x\"); return 1) : p(B(t), :n, n - 1); 1)\ne(x::Int)::Int = p(B(1), :s, x)", "e(9)")
