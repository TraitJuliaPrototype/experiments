# ne9, the second round (E-805): attacks on its own changes: `invoke`, declared functions of Julia's, notes by constants. Cases
# of ../ne9-review/harness.jl:   second.sh <label>
module Plain          # (another owner's code that no check reads)
export any1, str1, thrower, anyput, some
any1(x) = x + 1
str1(x::String) = x
some(x) = (Base.inferencebarrier(x > 5 ? "a" : 1) + 1; nothing)
str1(x::Int) = push!(Int[], "a")
thrower(x, s) = throw(ArgumentError(string(x, s)))
anyput(r, s, v) = (setproperty!(r, s, v); nothing)
end
A[] = "export Rec\nmutable struct Rec; n::Int; s::String; end"
c(n, want, body, call) = push!(C, (n, want, "using ..Plain\n" * body, call, occursin("Rec(", body) ? A[] : ""))
E1(ex) = "function e(x::Int)::Int\n    $ex\n    return 0\nend"
raising(n, ex; pre = "") = c(n, :refuse, pre * "\n" * E1(ex), "e(1)")
fine(n, ex; pre = "") = c(n, :pass, pre * "\n" * E1(ex), "e(1)")
# invoke: another package's, Julia's, the module's own; at types, constants, a union; a method named by a type variable
raising("inv-dep", "invoke(any1, Tuple{Any}, \"a\")"); fine("inv-dep-ok", "invoke(any1, Tuple{Any}, x)")
raising("inv-dep-const", "invoke(anyput, Tuple{Any,Any,Any}, Rec(1, \"a\"), :n, \"one\")"); fine("inv-dep-const-ok", "invoke(anyput, Tuple{Any,Any,Any}, Rec(1, \"a\"), :s, \"one\")")
raising("inv-dep-union", "y = x > 0 ? \"a\" : 1; invoke(any1, Tuple{Any}, y)"); fine("inv-dep-union-ok", "y = x > 0 ? 1.0 : 1; invoke(any1, Tuple{Any}, y)")
fine("inv-purpose", "x < 0 && invoke(thrower, Tuple{Any,Any}, x, \"b\")"); fine("inv-purpose-const", "x < 0 && invoke(thrower, Tuple{Any,Any}, 3, \"b\")")
c("inv-outside", :any, E1("y = x > 0 ? 1 : \"a\"; invoke(str1, Tuple{String}, y)"), "e(0)"); c("inv-outside2", :any, E1("y = x > 0 ? 1.5 : \"a\"; invoke(str1, Tuple{String}, y)"), "e(0)")
raising("inv-other", "invoke(str1, Tuple{Int}, x)"); fine("inv-shadowed", "invoke(any1, Tuple{Any}, x); invoke(str1, Tuple{String}, \"a\")")
raising("inv-own", "invoke(o, Tuple{Any}, x)"; pre = "o(y) = push!(Int[], \"a\")\no(y::Int) = [y]"); fine("inv-own-ok", "invoke(o, Tuple{Any}, x)"; pre = "o(y) = 1\no(y::Int) = push!(Int[], y)")
raising("inv-own-const", "invoke(o, Tuple{Any,Symbol}, Rec(1, \"a\"), :n)"; pre = "o(r, s::Symbol) = (setproperty!(r, s, \"one\"); nothing)"); fine("inv-own-const-ok", "invoke(o, Tuple{Any,Symbol}, Rec(1, \"a\"), :s)"; pre = "o(r, s::Symbol) = (setproperty!(r, s, \"one\"); nothing)")
raising("inv-nomethod", "invoke(any1, Tuple{Any,Any}, x, x)"); fine("inv-super", "invoke(show, Tuple{IO,Any}, devnull, x)"); fine("inv-super-str", "invoke(print, Tuple{IO,Any}, devnull, \"a\")")
fine("inv-kw-base", "invoke(sort, Tuple{Any}, [3, x]; rev = true)"); fine("inv-eq", "invoke(==, Tuple{Any,Any}, x, 2)"); raising("inv-declared", "invoke(isless, Tuple{Tuple,Tuple}, (1, \"a\"), (1, x))")
raising("inv-T", "o(Any, \"a\")"; pre = "o(::Type{T}, y) where {T} = invoke(any1, Tuple{T}, y)"); fine("inv-T-ok", "o(Any, x)"; pre = "o(::Type{T}, y) where {T} = invoke(any1, Tuple{T}, y)")
c("inv-open", :any, "e(x::T) where {T} = (invoke(any1, Tuple{Any}, 1); x)", "e(1)")
# a declared function of Julia's: a value, a union, a trait's box, on purpose, below a constant
fine("dcl-ok", "isless((0, \"a\"), (1, x))"); fine("dcl-same", "isless((x, \"a\"), (1, \"b\"))"); c("dcl-some", :any, E1("isless((x, \"a\"), (1, x))"), "e(1)")
raising("dcl-union", "y = x > 0 ? \"a\" : 1; isless((y,), (1,))"); fine("dcl-union-ok", "y = x > 0 ? 2.0 : 1; isless((y,), (1,))")
raising("dcl-eq", "isequal(1, 2) || isless((\"a\", 1), (x, 1))"); fine("dcl-hash", "hash((x, \"a\"), UInt(1))"); fine("dcl-eq-ok", "(x, \"a\") == (\"a\", x)")
fine("dcl-missing", "isless(missing, (x > 0 ? missing : 1))"); fine("dcl-show", "show(devnull, (x, \"a\"))"); fine("dcl-len", "length((x, \"a\")) + length(\"ab\") + length([x])")
raising("dcl-own", "o((1, \"a\"), (1, x))"; pre = "o(a::T, b::S) where {T,S} = isless(a, b)"); fine("dcl-own-ok", "o((0, \"a\"), (1, x))"; pre = "o(a::T, b::S) where {T,S} = isless(a, b)")
fine("dcl-sqrt", "x < 0 && isless(sqrt(-1.0), 1.0)"); fine("dcl-conv", "convert(Float64, x) + convert(Int, 2.0)"); c("dcl-inexact", :any, E1("x < 0 && convert(Int, 2.5)"), "e(1)")
# notes by constants: a frame's faults at one constant beside another, in a loop, in recursion, in a cycle, given up by Julia
O = "o(r::Rec, s::Symbol)::Nothing = (setproperty!(r, s, \"one\"); nothing)\n"
c("note-both", :refuse, "export o\n" * O * "g(r::Rec)::Nothing = o(r, :s)\ne(x::Int)::Int = (r = Rec(1, \"a\"); g(r); o(r, :n); 0)", "e(1)")
c("note-good", :pass, "export o\n" * O * "g(r::Rec)::Nothing = o(r, :s)\ne(x::Int)::Int = (r = Rec(1, \"a\"); g(r); o(r, :s); 0)", "e(1)")
c("note-after", :refuse, "export o, z\n" * O * "e(x::Int)::Int = 0\nz(x::Int)::Int = (o(Rec(1, \"a\"), :n); 0)", "z(1)")
c("note-before", :refuse, "export a, o\na(x::Int)::Int = (o(Rec(1, \"a\"), :n); 0)\n" * O * "e(x::Int)::Int = 0", "a(1)")
c("rec-down", :pass, "o(r::Rec, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, \"one\"); nothing) : o(r, s, n - 1)\ne(x::Int)::Int = (o(Rec(1, \"a\"), :s, 5); 0)", "e(1)")
c("rec-down-bad", :refuse, "o(r::Rec, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, \"one\"); nothing) : o(r, s, n - 1)\ne(x::Int)::Int = (o(Rec(1, \"a\"), :n, 5); 0)", "e(1)")
c("rec-open", :pass, "o(r::Rec, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, \"one\"); nothing) : o(r, s, n - 1)\ne(x::Int)::Int = (o(Rec(1, \"a\"), :s, x); 0)", "e(1)")
c("mutual", :pass, "p(r::Rec, s::Symbol, n::Int)::Int = n <= 0 ? (setproperty!(r, s, \"one\"); 0) : q(r, s, n - 1)\nq(r::Rec, s::Symbol, n::Int)::Int = n <= 0 ? 1 : p(r, s, n - 1)\ne(x::Int)::Int = p(Rec(1, \"a\"), :s, x)", "e(1)")
c("mutual-bad", :refuse, "p(r::Rec, s::Symbol, n::Int)::Int = n <= 0 ? (setproperty!(r, s, \"one\"); 0) : q(r, s, n - 1)\nq(r::Rec, s::Symbol, n::Int)::Int = n <= 0 ? 1 : p(r, s, n - 1)\ne(x::Int)::Int = p(Rec(1, \"a\"), :n, 0)", "e(1)")
c("fib", :pass, "f(n::Int)::Int = n < 2 ? n : f(n - 1) + f(n - 2)\ne(x::Int)::Int = f(12) + f(x)", "e(3)")
c("ack", :pass, "f(m::Int, n::Int)::Int = m == 0 ? n + 1 : n == 0 ? f(m - 1, 1) : f(m - 1, f(m, n - 1))\ne(x::Int)::Int = f(2, 3) + f(1, x)", "e(3)")
# recursion with a literal: the attempt at constants meets the frame Julia is still inferring
c("lit-flag", :pass, "f(n::Int, b::Bool)::Int = n <= 0 ? (b ? 1 : 0) : f(n - 1, true) + 1\ne(x::Int)::Int = f(x, false)", "e(3)")
c("lit-acc", :pass, "f(v::Vector{Int}, i::Int)::Int = i > length(v) ? 0 : v[i] + (v[i] == 3 ? f(v, 1) : f(v, i + 1))\ne(x::Int)::Int = f([x], 1)", "e(1)")
c("lit-mutual", :pass, "p(n::Int, b::Bool)::Int = n <= 0 ? 0 : q(n - 1, true) + 1\nq(n::Int, b::Bool)::Int = n <= 0 ? 1 : p(n - 1, false) + (b ? 1 : 2)\ne(x::Int)::Int = p(x, true)", "e(3)")
c("lit-union", :pass, "f(n::Int, s::Symbol)::Union{Int,String} = n <= 0 ? \"a\" : (y = f(n - 1, :a); y isa Int ? y + 1 : length(y))\ne(x::Int)::Int = (y = f(x, :b); y isa Int ? y : 0)", "e(3)")
c("lit-undeclared", :pass, "f(n::Int, b::Bool) = n <= 0 ? (b ? 1 : 0) : f(n - 1, true) + 1\ne(x::Int)::Int = f(x, false)", "e(3)")
c("lit-bad", :refuse, "o(r::Rec, s::Symbol, n::Int)::Nothing = n == 0 ? (setproperty!(r, s, \"one\"); nothing) : o(r, :n, n - 1)\ne(x::Int)::Int = (o(Rec(1, \"a\"), :s, 5); 0)", "e(1)")
c("lit-bad-mutual", :refuse, "p(r::Rec, s::Symbol, n::Int)::Int = n <= 0 ? (setproperty!(r, s, \"one\"); 0) : q(r, n - 1)\nq(r::Rec, n::Int)::Int = n <= 0 ? 1 : p(r, :n, n - 1)\ne(x::Int)::Int = p(Rec(1, \"a\"), :s, x)", "e(2)")
c("lit-closure", :pass, "function e(x::Int)::Int\n    f(n::Int, b::Bool)::Int = n <= 0 ? (b ? 1 : 0) : f(n - 1, true) + 1\n    return f(x, false)\nend", "e(3)")
c("lit-tuple", :pass, "f(t::Tuple{}, k::Int)::Int = k\nf(t::Tuple{Int,Vararg{Int}}, k::Int)::Int = f(Base.tail(t), 1) + t[1]\ne(x::Int)::Int = f((x, x, x), 0)", "e(3)")
fine("inv-splat", "invoke(any1, Tuple{Any}, (x,)...)"); raising("inv-splat-bad", "invoke(any1, Tuple{Any}, (string(x),)...)"); fine("inv-opt", "invoke(max, Tuple{Any,Any}, x, 2)")
c("inv-va", :pass, "e(a::Int...)::Int = (invoke(any1, Tuple{Any}, a[1]); 0)", "e(1)")
# another package's method that no check read: a call is refused as not yet; an `invoke` asks no obligation (finding 456)
raising("obl-call", "some(9)"); raising("obl-invoke", "invoke(some, Tuple{Any}, 9)")
