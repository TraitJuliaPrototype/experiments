# E-943 (b): the report's cost at definitions and memberships, by user instructions around the process (cost.sh takes off case 0).
#     julia cost.jl <case> <n>
using TraitWorld
const CASE, N = ARGS[1], parse(Int, ARGS[2])
@trait Shape; @trait Table
abstract type AV end
for i in 1:N; @eval struct $(Symbol(:C, i)) <: AV end; end
q(xs...) = for x in xs; Core.eval(Main, x); end
if CASE == "plain"            # a function with no method at a trait
    for i in 1:N; q(:(f(::$(Symbol(:C, i))) = $i)); end
elseif CASE == "closed"       # closed methods beside 20 methods at a trait, none a union
    for i in 1:20; q(:(f(::Shape, ::$(Symbol(:C, i))) = $i)); end
    for i in 21:N; q(:(f(::$(Symbol(:C, i)), ::Int) = $i)); end
elseif CASE == "twins"        # the same beside 20 methods at a union with a trait: each is asked against 20 twins
    for i in 1:20; q(:(f(::Union{$(Symbol(:C, i)),Shape}) = $i)); end
    for i in 21:N; q(:(f(::$(Symbol(:C, i)), ::Int) = $i)); end
elseif CASE == "member"       # memberships at a trait with 20 methods, each beside a union with another trait
    for i in 1:20; q(:($(Symbol(:g, i))(::Shape) = 1), :($(Symbol(:g, i))(::Union{Missing,Table}) = 2)); end
    for i in 1:N; q(:(@implement Shape $(Symbol(:C, i)))); end
end
