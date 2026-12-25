# callside.jl <n>: the set is in the call's type alone (a declared bound, `Vector{<:X}`), the method names the member or a variable; and a method defined twice.
# A program per row: the caller compiled and asked before `@implement`, then asked again, against new code.
using TraitWorld
@trait X; @trait P{A}
struct D; x::Int; end; struct M; x::Int; end; struct Fi{T<:X}; x::Int; end; struct Fp{T<:P}; x::Int; end; abstract type AS{T} end; struct Su{T<:X} <: AS{T}; x::Int; end; struct Ve{T<:X} <: AbstractVector{T}; x::Int; end
Base.size(::Ve) = (0,)
const C = Ref{Any}(0); ask(f) = try Base.invokelatest(f) catch e; nameof(typeof(e)) end
const ROWS = [ # methods; the call; the value after
 ("f(::D) = 1; f(::Any) = 0", "f(C[]::X)", "D(1)"), ("f(::D) = 1", "f(C[]::X)", "D(1)"), ("f(::D) = 1", "f(C[]::Union{Nothing,X})", "D(1)"), ("f(::D) = 1", "f(C[]::P)", "D(1)"),
 ("f(::Vector{D}) = 1; f(::Any) = 0", "f(C[]::Vector{<:X})", "D[]"), ("f(::Vector{D}) = 1", "f(C[]::Vector{<:X})", "D[]"), ("f(::Vector{D}) = 1", "f(C[]::Vector{<:P})", "D[]"), ("f(::AbstractVector{D}) = 1; f(::Any) = 0", "f(C[]::Vector{<:X})", "D[]"),
 ("f(::AS{D}) = 1; f(::Any) = 0", "f(C[]::Su)", "Su{D}(1)"), ("f(::AS{D}) = 1", "f(C[]::Su)", "Su{D}(1)"), ("f(::AbstractVector{D}) = 1; f(::Any) = 0", "f(C[]::Ve)", "Ve{D}(1)"),
 ("f(::Type{D}) = 1; f(::Any) = 0", "f(C[]::Type{<:X})", "D"), ("f(::Fi{<:D}) = 1; f(::Any) = 0", "f(C[]::Fi)", "Fi{D}(1)"), ("f(::Fp{<:D}) = 1; f(::Any) = 0", "f(C[]::Fp)", "Fp{D}(1)"),
 ("f(::Type{T}, ::AS{T}) where T = 1; f(a, b) = 0", "f(D, C[]::Su)", "Su{D}(1)"), ("f(::Type{Vector{T}}, ::AS{T}) where T = 1", "f(Vector{D}, C[]::Su)", "Su{D}(1)"), ("f(::T, ::AS{T}) where T = 1; f(a, b) = 0", "f(D(1), C[]::Su)", "Su{D}(1)"),
 ("f(::AS{T}, ::Vector{T}) where T = 1; f(a, b) = 0", "f(C[]::Su, D[])", "Su{D}(1)"), ("f(::Vector{T}, ::Vector{T}) where T = 1; f(a, b) = 0", "f(C[]::Vector{<:X}, D[])", "D[]"), ("f(::AbstractVector{T}, ::Type{T}) where T = 1; f(a, b) = 0", "f(C[]::Ve, D)", "Ve{D}(1)"),
 ("f(::X) = 1; f(::X) = 2", "f(D(1))", "0"), ("f(::X) = 1; f(::X) = 2; f(::Any) = 0", "f(D(1))", "0"), ("f(::Type{T}) where {T<:X} = 1; f(::Type{T}) where {T<:X} = 2", "f(D)", "0"), ("f(::Type{T}, ::T) where T = 1; f(::Type{T}, ::T) where T = 2; f(a, b) = 0", "f(X, D(1))", "0"), ("f(::P) = 1; f(::P) = 2", "f(D(1))", "0"),
 ("f(::X) = 1; f(::X) = 2; f(::X) = 3", "f(C[])", "D(1)")]
n = parse(Int, ARGS[1]); (ms, call, v) = ROWS[n]
@implement X M
@implement P{Int} M
foreach(s -> eval(Meta.parse(s)), split(ms, "; ")); f1 = eval(Meta.parse("() -> $call"))
b = ask(f1); C[] = occursin("Vector{<:", call) ? M[] : occursin("Type{<:", call) ? M : occursin("Su", call) ? Su{M}(1) : occursin("Ve", call) ? Ve{M}(1) : occursin("Fi", call) ? Fi{M}(1) : occursin("Fp", call) ? Fp{M}(1) : M(1); m = ask(f1); ask(f1)
@implement X D
@implement P{Int} D
C[] = eval(Meta.parse(v)); print(rpad("$n $ms", 84), rpad(call, 28), b, " M ", m, " -> "); flush(stdout)
o = ask(f1); w = ask(eval(Meta.parse("() -> $call"))); println(o, ", new ", w, o === w ? "" : "   WRONG")
