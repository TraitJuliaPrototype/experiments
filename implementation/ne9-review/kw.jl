# the pattern of finding 452: a keyword function's `Core.kwcall` method is no entry, so its body is read only at the positional call's defaults
A[] = ""
N1 = "o(s::String)::Int = 1\n"
k(n, body, call; want = :refuse) = c("kw-" * n, want, N1 * body, call)
k("required", "e(x::Int; k::Int)::Int = o(k)", "e(1; k = 2)")
k("required-push", "e(x::Int; k::Int)::Int = push!(Int[], \"x\")[1]", "e(1; k = 2)")
k("default", "e(x::Int; k::Int = 1)::Int = o(k)", "e(1; k = 2)")
k("union", "e(x::Int; k::Union{Int,String} = \"a\")::Int = o(k)", "e(1; k = 2)")
k("untyped", "e(x::Int; k = \"a\")::Int = o(k)", "e(1; k = 2)")
k("trait", "e(x::Int; k::T = 1) where {T <: Base.Arithmetic} = k isa Int ? 1 : o(k)", "e(1; k = 2.0)")
k("slurp", "e(x::Int; k...)::Int = isempty(k) ? 1 : o(x)", "e(1; a = 1)")
k("branch", "e(x::Int; k::Int = 1)::Int = k > 1 ? o(k) : 1", "e(1; k = 2)")
k("ok", "e(x::Int; k::Int = 1)::Int = k + x", "e(1; k = 2)"; want = :pass)
