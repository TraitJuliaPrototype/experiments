# The cases that the comparison (E-1031) brought, by hand on the build: what the check says of each, and what the run does.
#     build/run.sh differ
include("common.jl")
readall(M, lines) = nothing          # everything here is exported, so the check reads it
PREA = "using TraitWorld\n@enforce_fully_typed @trait_module\nexport M, S, N, Vec, X, op, f, g\nstruct M end\nstruct S end\nstruct N end\nstruct Vec{T}; a::T; b::T; end\n@trait X begin op(x::X)::M end\nop(x::N)::M = M()\n@implement X N\n"
tA(n, body, call) = (mod("module A$n\n$PREA$body\nend"); A = getfield(Main, Symbol("A$n")); tr(body, () -> call(A)))
println("== a box made of a value that is not in the trait")
tA(1, "function f(x::M)::Dynamic{X}; x; end", A -> A.f(A.M()))
tA(2, "function f(x::M)::Dynamic{X}; Dynamic{X}(x); end", A -> A.f(A.M()))
tA(3, "function f(x::T)::Dynamic{X} where {T}; x; end", A -> A.f(A.M()))
tA(4, "function f(x::T)::Dynamic{X} where {T}; Dynamic{X}(x); end", A -> A.f(A.M()))
tA(5, "struct C; d::Dynamic{X}; end\nfunction f(x::M)::C; C(x); end", A -> A.f(A.M()))
tA(6, "function f(x::M)::X; x; end", A -> A.f(A.M()))
tA(7, "function f(x::Vec{T})::Dynamic{X} where {T}; x.a; end", A -> A.f(A.Vec(A.M(),A.M())))
tA(8, "function g(x::Dynamic{X})::M; op(x); end\nfunction f(x::M)::M; g(x); end", A -> A.f(A.M()))
println("== a variable bounded by a union")
tA(11, "function f(x::T)::T where {T <: Union{M,S}}; x; end", A -> A.f(A.M()))
tA(12, "function f(x::T)::Vec{T} where {T <: Union{M,S}}; Vec(x, x); end", A -> A.f(A.M()))
tA(13, "function f(x::Vec{T})::T where {T <: Union{M,S}}; x.a; end", A -> A.f(A.Vec(A.M(),A.M())))
tA(14, "function f(x::T, y::T)::Union{M,S} where {T <: Union{M,S}}; x; end", A -> A.f(A.M(), A.M()))
# read at the union itself, in a parameter too: each of these lacks a method at a member, and needs no trait
vm(A) = A.Vec(A.M(), A.M())
tA(15, "function f(x::Vec{T})::Vec{Union{M,S}} where {T <: Union{M,S}}; x; end", A -> A.f(vm(A)))
tA(16, "function g(x::Vec{Union{M,S}})::M; M(); end\nfunction f(x::Vec{T})::M where {T <: Union{M,S}}; g(x); end", A -> A.f(vm(A)))
tA(17, "function g(x::Vec{T}, y::T)::M where {T}; M(); end\nfunction f(x::Vec{T}, y::S)::M where {T <: Union{M,S}}; g(x, y); end", A -> A.f(vm(A), A.S()))
tA(18, "struct C; a::Vec{Union{M,S}}; end\nfunction f(x::Vec{T})::C where {T <: Union{M,S}}; C(x); end", A -> A.f(vm(A)))
tA(19, "function f(x::T)::M where {T <: Union{M,S}}; x; end", A -> A.f(A.S()))
println("== a struct made of values of a type with a variable in it")
tA(21, "function f(x::Vec{T})::Vec{Vec{T}} where {T}; Vec(x, x); end", A -> A.f(A.Vec(A.M(),A.M())))
tA(22, "function g(x::T, y::T)::T where {T}; x; end\nfunction f(x::Vec{T})::Vec{T} where {T}; g(x, x); end", A -> A.f(A.Vec(A.M(),A.M())))
tA(23, "struct One{T}; a::T; end\nfunction f(x::Vec{T})::One{Vec{T}} where {T}; One(x); end", A -> A.f(A.Vec(A.M(),A.M())))
tA(24, "function f(x::Vec{T})::Vec{Vec{T}} where {T}; Vec{Vec{T}}(x, x); end", A -> A.f(A.Vec(A.M(),A.M())))
println("== the operation's own name as an argument's")
mod("module E1\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport M, X, op\nstruct M end\n@trait X begin op(op::X)::M end\nop(x::M)::M = x\n@implement X M\nend")
tr("op(Dynamic{X}(M()))", () -> Main.E1.op(Dynamic{Main.E1.X}(Main.E1.M())))
PREB = "using TraitWorld\n@enforce_fully_typed @trait_module\nexport M, N, S, Vec, X, op, Y, oy, f, g, h\nstruct M end\nstruct N end\nstruct S end\nstruct Vec{T}; a::T; b::T; end\n@trait X begin op(x::X)::M end\nop(x::N)::M = M()\n@implement X N\n@trait Y begin oy(x::Y)::M end\noy(x::S)::M = M()\n@implement Y S\noy(x::N)::M = M()\n@implement Y N\n"
tB(n, body, call) = (mod("module B$n\n$PREB$body\nend"); A = getfield(Main, Symbol("B$n")); tr(body, () -> call(A)))
println("== a narrower method with another result, defined after and before")
tB(11, "function f(x::T)::T where {T}; x; end\nfunction f(x::Vec{M})::M; x.a; end\nfunction g(x::T)::T where {T}; f(x); end", A -> A.g(A.Vec(A.M(),A.M())))
tB(12, "function f(x::Vec{M})::M; x.a; end\nfunction f(x::T)::T where {T}; x; end\nfunction g(x::T)::T where {T}; f(x); end", A -> A.g(A.Vec(A.M(),A.M())))
tB(13, "function f(x::T)::M where {T<:X}; op(x); end\nfunction f(x::N)::S; S(); end\nfunction g(x::T)::M where {T<:X}; f(x); end", A -> A.g(A.N()))
println("== a narrower method at a trait or a union: its result at each value, and not at the signature alone; N and S are in Y")
GF = "function g(x::T)::T where {T}; x; end\nfunction f(x::T)::T where {T}; g(x); end\n"
tB(81, GF * "function g(x::Y)::Dynamic{Y}; Dynamic{Y}(x); end", A -> A.f(A.S()))
tB(82, GF * "function g(x::Union{M,S})::Union{M,S}; M(); end", A -> A.f(A.S()))
tB(83, GF * "function g(x::Y)::Y; N(); end", A -> A.f(A.S()))
tB(84, GF * "function g(x::Union{M,S})::Union{M,S}; x; end", A -> A.f(A.S()))
tB(85, GF * "function g(x::Y)::Y; x; end", A -> A.f(A.S()))
println("== an exported helper that passes only because nothing is asked of the membership")
tB(21, "@implement Y Vec{T} where {T}\nfunction f(x::Vec{T})::M where {T}; oy(x); end", A -> A.f(A.Vec(A.M(),A.M())))
tB(22, "@implement Y Vec{T} where {T}\nfunction f(x::Vec{T})::M where {T}; g(x); end\nfunction g(x::T)::M where {T<:Y}; oy(x); end", A -> A.f(A.Vec(A.M(),A.M())))
println("== a membership that comes after two methods, and brings their results into conflict")
tB(31, "function f(x::M)::S; S(); end\nfunction f(x::T)::T where {T<:X}; x; end\nfunction g(x::T)::T where {T<:X}; f(x); end\nop(x::M)::M = x\n@implement X M", A -> A.g(A.M()))
tB(32, "op(x::M)::M = x\n@implement X M\nfunction f(x::M)::S; S(); end\nfunction f(x::T)::T where {T<:X}; x; end\nfunction g(x::T)::T where {T<:X}; f(x); end", A -> A.g(A.M()))
tB(33, "function f(x::M)::S; S(); end\nfunction f(x::X)::X; x; end\nfunction g(x::X)::X; f(x); end\nop(x::M)::M = x\n@implement X M", A -> A.g(A.M()))
tB(34, "function f(x::M)::S; S(); end\nfunction f(x::X)::X; x; end\nfunction g(x::T)::X where {T<:X}; f(x); end\nop(x::M)::M = x\n@implement X M", A -> A.g(A.M()))
tB(35, "op(x::M)::M = x\n@implement X M\nfunction f(x::M)::S; S(); end\nfunction f(x::X)::X; x; end\nfunction g(x::X)::X; f(x); end", A -> A.g(A.M()))
tB(36, "op(x::M)::M = x\n@implement X M\nfunction f(x::X)::X; x; end\nfunction f(x::M)::S; S(); end\nfunction g(x::X)::X; f(x); end", A -> A.g(A.M()))
println("== two right methods, in both orders")
tB(41, "function f(x::Vec{T})::Vec{T} where {T}; x; end\nfunction f(x::T)::T where {T}; x; end", A -> A.f(A.M()))
tB(42, "function f(x::T)::T where {T}; x; end\nfunction f(x::Vec{T})::Vec{T} where {T}; x; end", A -> A.f(A.M()))
println("== a method replaced by one with another result")
tB(51, "function f(x::M)::S; S(); end\nfunction f(x::M)::M; x; end", A -> A.f(A.M()))
println("== two methods of the module that tie")
VT, TV = "function f(x::Vec{T}, y::Q)::M where {T,Q}; M(); end", "function f(x::T, y::Vec{Q})::M where {T,Q}; M(); end"
MT, TM = "function f(x::M, y::T)::M where {T}; M(); end", "function f(x::T, y::M)::M where {T}; M(); end"
v(A) = A.Vec(A.M(), A.M())
tB(71, "$VT\n$TV\nfunction g(x::Vec{T})::M where {T}; f(x, x); end", A -> A.g(v(A)))
tB(72, "$VT\n$TV\nfunction g(x::Vec{M})::M; f(x, x); end", A -> A.g(v(A)))
tB(73, "$MT\n$TM\nfunction g(x::M)::M; f(x, x); end", A -> A.g(A.M()))
tB(74, "$MT\n$TM\nfunction g(x::T, y::M)::M where {T}; f(x, y); end", A -> A.g(A.M(), A.M()))
tB(75, "$MT\n$TM\nfunction g(x::T, y::T)::M where {T}; f(M(), x); end", A -> A.g(A.M(), A.M()))
tB(76, "function f(x::M, y::X)::M; M(); end\nfunction f(x::X, y::M)::M; M(); end\nfunction g(x::T, y::M)::M where {T<:X}; f(x, y); end\nop(x::M)::M = x\n@implement X M", A -> A.g(A.M(), A.M()))
println("== x isa X, and then the value as its own type")
tB(61, "function f(x::T)::T where {T}; x isa X ? x : x; end", A -> A.f(A.M()))
println("== who adds a member: P and Q, each fully typed")
P(n, own) = "module Pq$n\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport M, N, Y, oy\nstruct M end\nstruct N end\n@trait Y begin oy(x::Y)::M end\n$own\nend"
Q(n, body) = "module Qq$n\nusing TraitWorld, ..Pq$n\n@enforce_fully_typed @trait_module\nimport ..Pq$n: oy\nexport S\nstruct S end\n$body\nend"
const OWN = "oy(x::N)::M = M()\n@implement Y N"
for (n, (own, body)) in enumerate([("", "oy(x::S)::M = M()\n@implement Y S"), (OWN, "oy(x::S)::M = M()\n@implement Y S"), ("oy(x::N) = M()\n@implement Y N", "oy(x::S)::M = M()\n@implement Y S"), (OWN, "oy(x::S) = M()\n@implement Y S"), (OWN, "@implement Y S\noy(x::S)::M = M()")])
    println("-- P: ", replace(own, '\n' => "; "), "   Q: ", replace(body, '\n' => "; ")); mod(P(n, own)); mod(Q(n, body))
end

println("== a value known by Y where X is asked; N is in Y and not in X")
# a value known by a trait Y put where the trait X is asked; N in Y and not in X, and Y has `Self` in two places or as its result
i = 0
for ops in ("oy(x::Y, y::Self)::M", "oy(x::Y)::Self", "oy(x::Y)::Vec{Self}", "oy(x::Y)::M"), (what, body) in (
      "result ::X" => "function f(x::T)::X where {T<:Y}; x; end",
      "field ::X" => "struct C; d::X; end\nfunction f(x::T)::C where {T<:Y}; C(x); end",
      "Vec{X}(x, x)" => "function f(x::T)::Vec{X} where {T<:Y}; Vec{X}(x, x); end",
      "argument ::X" => "function g(x::X)::M; M(); end\nfunction f(x::T)::M where {T<:Y}; g(x); end",
      "argument T<:X" => "function g(x::T)::M where {T<:X}; M(); end\nfunction f(x::T)::M where {T<:Y}; g(x); end",
      "box of X" => "function f(x::T)::Dynamic{X} where {T<:Y}; x; end",
      "value known as Y" => "function f(x::Y)::X; x; end",
      "no bound" => "function f(x::T)::X where {T}; x; end",
      "no bound, box" => "function f(x::T)::Dynamic{X} where {T}; x; end")
    global i += 1
    two = occursin("y::Self", ops); res = occursin("::Self", ops) && !two ? "::N = x" : occursin("Vec{Self}", ops) ? "::Vec{N} = Vec(x, x)" : "::M = M()"
    src = "module Pc$i\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport M, N, X, Y, op, oy, f, g, Vec\nstruct M end\nstruct N end\nstruct Vec{T}; a::T; b::T; end\n@trait X begin op(x::X)::M end\nop(x::M)::M = x\n@implement X M\n@trait Y begin $ops end\n" * (two ? "oy(x::N, y::N)" : "oy(x::N)") * res * "\n@implement Y N\n" * body * "\nend"
    v = try Core.eval(Main, Meta.parse(src)); "PASSES " catch e; e = errline(e); occursin("refused 1", e) ? "refused" : first(e, 150) end
    P = getfield(Main, Symbol("Pc$i"))
    r = try Base.invokelatest(() -> P.f(P.N())); "gives a value" catch e; string(nameof(typeof(e))) end
    println(rpad(ops, 24), rpad(what, 20), v, "   f(N()): ", r)
end
println("== an operation with `Self` twice, at a box that the code names (1263): in the trait's module with a member there, without one, in another module")
PX = "using TraitWorld\n@enforce_fully_typed @trait_module\nexport M, X, op, f, g\nstruct M end\n@trait X begin op(x::X, y::Self)::M end\n"
MX, CX = "op(x::M, y::M)::M = x\n@implement X M", "function f(x::Dynamic{X})::M; op(x, x); end"
mod("module D1\n$PX$CX\nend")
mod("module D2\n$PX$MX\n$CX\nend"); tr("f(box) in D2", () -> Base.invokelatest(Main.D2.f, Dynamic{Main.D2.X}(Main.D2.M())))
mod("module D3\n$PX$MX\nend"); mod("module D4\nusing TraitWorld, ..D3\n@enforce_fully_typed @trait_module\nexport f\n$CX\nend"); tr("f(box) in D4", () -> Base.invokelatest(Main.D4.f, Dynamic{Main.D3.X}(Main.D3.M())))
mod("module D5\n$PX$MX\nfunction f(x::T)::M where {T<:X}; op(x, x); end\nend"); tr("f(box) in D5, by a variable", () -> Base.invokelatest(Main.D5.f, Dynamic{Main.D5.X}(Main.D5.M())))
println("== a variable bounded by a union, with Julia's own vectors")
mod("module V1\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport g, f\nfunction g(v::Vector{T}, x::T)::Int where {T}; length(v); end\nfunction f(v::Vector{T})::Int where {T<:Union{Int,Float64}}; g(v, 1); end\nend"); tr("f([1.5])", () -> Base.invokelatest(Main.V1.f, [1.5]))
mod("module V2\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport g, f\nfunction g(v::Vector{Union{Int,Float64}})::Int; length(v); end\nfunction f(v::Vector{T})::Int where {T<:Union{Int,Float64}}; g(v); end\nend"); tr("f([1])", () -> Base.invokelatest(Main.V2.f, [1]))
println("== a value known by its trait, read at its box; M and S in X, no box among the values")
i = 0
for (what, (body, call)) in (
   "g(::Dynamic{X}) at x::X" => ("function g(x::Dynamic{X})::M; M(); end\nfunction f(x::X)::M; g(x); end", A -> A.f(A.M())),
   "g(::Dynamic{X}) at T<:X" => ("function g(x::Dynamic{X})::M; M(); end\nfunction f(x::T)::M where {T<:X}; g(x); end", A -> A.f(A.M())),
   "g(::T, ::T) at x::X, y::X" => ("function g(x::T, y::T)::M where {T}; M(); end\nfunction f(x::X, y::X)::M; g(x, y); end", A -> A.f(A.M(), A.S())),
   "g(::T, ::T) at T<:X, Q<:X" => ("function g(x::T, y::T)::M where {T}; M(); end\nfunction f(x::T, y::Q)::M where {T<:X, Q<:X}; g(x, y); end", A -> A.f(A.M(), A.S())),
   "Vec(x, y) at x::X, y::X" => ("function f(x::X, y::X)::Vec; Vec(x, y); end", A -> A.f(A.M(), A.S())),
   "Vec(x, y)::Vec{Dynamic{X}} at x::X, y::X" => ("function f(x::X, y::X)::Vec{Dynamic{X}}; Vec(x, y); end", A -> A.f(A.M(), A.S())),
   "two fields typed X at g(T,T)" => ("struct C; a::X; b::X; end\nfunction g(x::T, y::T)::M where {T}; M(); end\nfunction f(x::C)::M; g(x.a, x.b); end", A -> A.f(A.C(A.M(), A.S()))),
   "Vec{T}(x, x)::Vec{Dynamic{X}} at T<:X" => ("function f(x::T)::Vec{Dynamic{X}} where {T<:X}; Vec{T}(x, x); end", A -> A.f(A.M())),
   "Vec{T} to Vec{Dynamic{X}}" => ("function g(x::Vec{Dynamic{X}})::M; M(); end\nfunction f(x::Vec{T})::M where {T<:X}; g(x); end", A -> A.f(A.Vec(A.M(), A.M()))),
   ), op in ("op(x::X)::M", "op(x::X, y::Self)::M")
    global i += 1; two = occursin("Self", op)
    src = "module W$i\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport M, S, Vec, X, op, f, g\nstruct M end\nstruct S end\nstruct Vec{T}; a::T; b::T; end\n@trait X begin $op end\n" * join(("op(x::$t$(two ? ", y::$t" : ""))::M = M()\n@implement X $t" for t in ("M", "S")), "\n") * "\n$body\nend"
    v = try Core.eval(Main, Meta.parse(src)); "PASSES " catch e; e isa Exception && occursin("refused 1", sprint(showerror, e)) ? "refused" : first(errline(e), 150) end
    A = getfield(Main, Symbol("W$i")); r = try string(Base.invokelatest(call, A)) catch e; first(errline(e), 110) end
    println(rpad(what, 42), rpad(op, 22), v, "  the run: ", r)
end
