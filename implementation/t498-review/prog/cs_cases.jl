# Hand-picked signatures at the check of a fully typed module: the check signature formed, the verdict, and a call.
using TraitWorld
module P
using TraitWorld
export Sh, Add, Er, A, B, plus, area, er
@trait Sh begin; area(s::Self)::Float64; end
@trait Er begin; @default_dynamic; er(s::Self)::Int; end
@trait Add begin; plus(a::Self, b::Self)::Self; end
struct A; end; struct B; end
area(::A) = 1.0; area(::B) = 2.0; plus(a::A, ::A) = a; plus(a::B, ::B) = a; er(::A) = 1; er(::B) = 2
for T in (A, B); @eval begin @implement Sh $T; @implement Add $T; @implement Er $T; end; end
end
using .P
const K = Ref(0)
function show_(def, call = "")
    nm = Symbol("Q", K[] += 1); io = IOBuffer(); err = nothing
    try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n$MODE @trait_module\nexport f\nstruct Boxy{T}; x::T; end\nstruct V{T,A<:AbstractVector{T}}; a::A; end\ntake2(a::T, b::T) where {T} = 1\nmk(::Type{T}, a::T) where {T} = 1\n$def\nend")) catch e; err = e isa LoadError ? e.error : e end
    M = Base.invokelatest(getglobal, Main, nm)
    println("\n", def)
    Base.invokelatest() do
        for m in (isdefined(M, :f) ? collect(methods(getglobal(M, :f))) : Method[])
            c = try TraitWorld.check_signature(m) catch e; println("    check_signature RAISES ", first(sprint(showerror, e), 200)); continue end
            println("    check signature: ", c.sig === nothing ? "none: $(c.unhandled)" : c.sig)
        end
    end
    println("    ", err === nothing ? "accepted" : "refused: " * join([strip(l) for l in split(sprint(showerror, err), '\n') if occursin(r"refusal|fault|boundary|no check|Error|nomethod"i, l)], " | ")[1:min(end, 700)])
    isempty(call) || println("    ", call, " => ", try repr(Core.eval(M, Meta.parse(call))) catch e; first(sprint(showerror, e), 120) end)
end
const MODE = length(ARGS) > 1 ? ARGS[2] : "@enforce_fully_typed"
for l in eachsplit(read(joinpath(@__DIR__, ARGS[1]), String), '\n'; keepempty = false)
    startswith(l, "#") && continue
    a = split(l, " ## "); show_(a[1], length(a) > 1 ? a[2] : "")
end
