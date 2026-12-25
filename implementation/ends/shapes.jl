# shapes.jl: finding 750 taken apart. One program per shape of the container's element type E and of the membership:
# a store of a D into a Vector{E} compiled when D was no member; `@implement` follows; the same store again.
# `dispatch` is a call of the same method from new code, `asked` what `hasmethod` says.
using TraitWorld
const CASES = [
  # name, the declarations before, the member's type, E, the membership that follows
  ("plain set, direct",             "@trait X", "D", "X", "@implement X D"),
  ("plain set, family",             "@trait C; @trait X; @implement X Vector{T} where {T<:C}", "Vector{D}", "X", "@implement C D"),
  ("Col, direct",                   "@trait X{T}", "D", "X", "@implement X{Int} D"),
  ("Col{Int}, direct",              "@trait X{T}", "D", "X{Int}", "@implement X{Int} D"),
  ("Col{<:Real}, direct",           "@trait X{T}", "D", "X{<:Real}", "@implement X{Int} D"),
  ("Col, family",                   "@trait C; @trait X{T}; @implement X{T} Vector{T} where {T<:C}", "Vector{D}", "X", "@implement C D"),
  ("Col{D}, family",                "@trait C; @trait X{T}; @implement X{T} Vector{T} where {T<:C}", "Vector{D}", "X{D}", "@implement C D"),
  ("Col{<:C}, family",              "@trait C; @trait X{T}; @implement X{T} Vector{T} where {T<:C}", "Vector{D}", "X{<:C}", "@implement C D"),
  ("Union{Nothing,X}, direct",      "@trait X", "D", "Union{Nothing,X}", "@implement X D"),
  ("Union{Nothing,Col}, direct",    "@trait X{T}", "D", "Union{Nothing,X}", "@implement X{Int} D"),
  ("Union{Nothing,X}, family",      "@trait C; @trait X; @implement X Vector{T} where {T<:C}", "Vector{D}", "Union{Nothing,X}", "@implement C D"),
  ("Vector{<:X}, direct",           "@trait X", "Vector{D}", "Vector{<:X}", "@implement X D"),
  ("Tuple{X,Int}, direct",          "@trait X", "Tuple{D,Int}", "Tuple{X,Int}", "@implement X D"),
  ("Type{<:X}, direct",             "@trait X", "Type{D}", "Type{<:X}", "@implement X D"),
  ("supertrait, direct",            "@trait X; @trait Y <: X", "D", "X", "@implement Y D"),
  ("supertrait of Col, direct",     "@trait X; @trait Y{T} <: X", "D", "X", "@implement Y{Int} D"),
]
val(s) = s == "D" ? "D(1.0)" : s == "Vector{D}" ? "D[]" : s == "Tuple{D,Int}" ? "(D(1.0),1)" : "D"
only_ = length(ARGS) > 0 ? parse(Int, ARGS[1]) : 0
for (i, (name, pre, D, E, imp)) in enumerate(CASES)
    only_ in (0, i) || continue
    m = Module(Symbol(:M, i)); Core.eval(m, :(using TraitWorld)); ev(s) = Core.eval(m, Meta.parseall(s))
    r = try
        ev("struct D; x::Float64; end"); foreach(ev, split(pre, "; "))
        ev("store(c) = (v = Vector{$E}(undef, 1); v[1] = c; true)")
        ev("conv(c) = (convert($E, c); true)")
        ev("lit(c) = (length($E[c]); true)")
        ev("ask(f, x) = try f(x) catch e; e isa Union{MethodError,TypeError} ? false : rethrow() end")
        q() = join([string(n, "=", ev("ask($n, $(val(D)))")) for n in ("store", "conv", "lit")], " ")
        a = q(); ev(imp); b = q()
        c = ev("ask(c -> (v = Vector{$E}(undef, 1); v[1] = c; true), $(val(D)))"); t = ev("hasmethod(Base._setindex!, Tuple{Vector{$E}, typeof($(val(D))), Int})"); s = ev("$(val(D)) isa $E")
        string("before ", a, " | after ", b, " new=", c, " hasmethod=", t, " isa=", s, occursin("false", b) || !c ? "   WRONG" : "")
    catch e; string("ERROR ", first(sprint(showerror, e), 200)) end
    println(rpad(name, 30), r); flush(stdout)
end
