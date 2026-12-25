# relate.jl: user methods that relate two arguments by a variable, with and without a fallback. "A call that found another
# method, or none, because the member was in no set" for each form of the relation, each type E the variable takes.
using TraitWorld
const FORMS = [("t(::Type{T}, x::T) where T", "", ""), ("t(::Type{T}, x::Union{T,Missing}) where T", "", ""), ("t(::Type{T}, x::Tuple{T,Int}) where T", "(", ",1)"),
    ("t(::Type{T}, x::Vector{<:T}) where T", "[", "]"), ("t(::Type{T}, x::Vector{S}) where {T, S<:T}", "[", "]"), ("t(::Type{T}, xs::T...) where T", "", ""),
    ("t(::Type{T}, x::S) where {T, S<:T}", "", ""), ("t(::Type{T}, x::Ref{<:T}) where T", "Ref(", ")"), ("t(::Type{Vector{T}}, x::Vector{<:T}) where T", "[", "]")]
const ES = [("X", "@trait X", "@implement X D"), ("Union{Nothing,X}", "@trait X", "@implement X D"), ("P", "@trait P{A}", "@implement P{Int} D"), ("P{Int}", "@trait P{A}", "@implement P{Int} D"),
    ("P{<:Real}", "@trait P{A}", "@implement P{Int} D"), ("Z", "@trait Z; @trait X <: Z", "@implement X D")]
n = 0; const ONLY = parse(Int, ARGS[1])       # a process per program: one can end by signal 4
for (form, l, r) in FORMS, (E, pre, imp) in ES, fb in (false, true)
    global n += 1; n == ONLY || continue; m = Module(Symbol(:M, n)); Core.eval(m, :(using TraitWorld)); ev(s) = Core.eval(m, Meta.parseall(s))
    print(rpad(form, 52), rpad(E, 18), fb ? "fallback " : "none     "); flush(stdout)
    res = try
        ev("struct D; x::Float64; end; const d = D(1.0)"); foreach(ev, split(pre, "; ")); ev(replace(form, "t(" => "t(") * " = 1"); fb && ev("t(@nospecialize(a), @nospecialize(b)) = 0")
        TT = startswith(form, "t(::Type{Vector") ? "Vector{$E}" : E
        ev("old() = t($TT, $(l)d$(r))"); ev("wide(@nospecialize(x)) = t($TT, x)")
        ev("ask(f) = try string(f()) catch e; e isa MethodError ? \"none\" : first(sprint(showerror, e), 60) end")
        a = ev("(ask(old), ask(() -> wide($(l)d$(r))))"); ev(imp); b = ev("(ask(old), ask(() -> wide($(l)d$(r))), ask(() -> t($TT, $(l)d$(r))))")
        string(a, " -> ", b, all(==("1"), b) ? "" : "   WRONG")
    catch e; string("ERROR ", first(sprint(showerror, e), 200)) end
    println(res)
end
