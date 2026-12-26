# an operation at a container of an unbounded `T` whose method needs the operation at `T` (Rust: `impl<T: Ord> Ord for Vec<T>`): A alone, a typed caller C at a type without it, the run
include("lib.jl")
mod("P0", "export Q\nstruct Q; a::Int; end"); Core.eval(Main, :(using Main.P0))
notes(M) = join([string(v.method.name, ": ", isempty(v.residuals) ? "no residual" : join([string(r.kind) for r in v.residuals], ",")) for v in Base.invokelatest(check_bounds, Base.invokelatest(getglobal, Main, M)).verdicts], "; ")
for (i, (r, b)) in enumerate([("Bool", "isless((x, 1), (y, 2))"), ("Bool", "isless([x], [y])"), ("Bool", "[x] < [y]"), ("Int", "cmp([x], [y])"), ("Int", "cmp((x, 1), (y, 2))"), ("Vector{Tuple{T,Int}}", "sort([(x, 1), (y, 2)])"), ("Tuple{T,Int}", "max((x, 1), (y, 2))"),
     ("Tuple{T,Int}", "minimum([(x, 1), (y, 2)])"), ("Bool", "isless(x => 1, y => 2)"), ("Bool", "isless((a = x,), (a = y,))"), ("Bool", "isless(Some(x), Some(y))"), ("Vector{T}", "[x] + [y]"), ("Vector{T}", "zero([x])"), ("Tuple{T,T}", "zero((x, y))"), ("Vector{T}", "-[x]"), ("Vector{T}", "2 * [x]"), ("Bool", "iszero([x])"), ("Bool", "issorted([(x, 1), (y, 2)])")])
    println("-- ", b)
    mod("K$i", "export g\nfunction g(x::T, y::T)::$r where {T}\n    return $b\nend"; n = 260) || continue
    ENG && println("    ", notes(Symbol("K$i")))
    mod("L$i", "using ..K$i, ..P0\nexport h\nfunction h(a::Int)::$(replace(r, r"\bT\b" => "Q"))\n    return K$i.g(Q(a), Q(2))\nend"; n = 300)
    isdefined(Main, Symbol("L$i")) && run("L$i.h(1)"; n = 150); typed("K$i.g(Q(3), Q(2))"; n = 200)
end
