# where the membership's check goes wrong: the declared result is compared with its variable free; and what `builds_ahead` says
include("lib.jl")
say(c) = println("    $c => ", try first(replace(repr(Base.invokelatest(include_string, Main, c)), r"\s+" => " "), 700) catch e; "RAISES " * clean(first(replace(sprint(showerror, unwrap_(e)), r"\s+" => " "), 330)) end)
A = "export Box1, g\nstruct Box1{T}\n    v::T\n    n::Int\nend\nfunction g(x::T)::Box1{T} where {T<:Base.Equatable}\n    return Box1{T}(x, 2)\nend\n"
mod("A1", A)
mod("P1m", "export P1\nstruct P1{E}\n    a::Int\n    e::E\nend\nfunction Base.:(==)(p::P1{E}, q::P1{E})::Bool where {E}\n    return p.a == q.a\nend\n@implement Base.Equatable P1{E} where {E}\n")
mod("P0m", "export P0\nstruct P0\n    a::Int\nend\nfunction Base.:(==)(p::P0, q::P0)::Bool\n    return p.a == q.a\nend\n@implement Base.Equatable P0\n")
mod("D1", "using ..A1, ..P1m\nexport h\nfunction h(a::Int)::Int\n    return g(P1(a, 2.5)).n\nend")
mod("D0", "using ..A1, ..P0m\nexport h\nfunction h(a::Int)::Int\n    return g(P0(a)).n\nend")
for d in ("D1", "D0"); say("$d.h(1)"); say("sprint(show, MIME\"text/plain\"(), TraitWorld.builds_ahead($d))"); end
say("TraitWorld._declared_set_problems(Base.Equatable, P0m.P0)")
say("TraitWorld._declared_set_problems(Base.Equatable, P1m.P1{Float64})")
say("TraitWorld._declared_set_problems(Base.Equatable, Int)")
say("P1m.P1(1, 2.5) == P1m.P1(1, 2.5)")
println("-- a package that declares its member after A's function is there, and another's function not its own business")
say("(struct Q0; a::Int; end; Base.:(==)(p::Q0, q::Q0)::Bool = p.a == q.a; @implement Base.Equatable Q0; A1.g(Q0(1)).n)")
println("-- the same function with the variable of the declared result bound at the member (in this process only)")
src = read(joinpath(pkgdir(TW), "src/declared.jl"), String); a = findfirst("function _declared_set_problems", src)[1]; b = findnext("\nend\n", src, a)[end]; text = src[a:b]
new = replace(text, "declared = e[2] isa TypeVar ? Any : e[2]" => "declared = Main.bound_result(e[1], tn, member, e[2])"); @assert new != text
function bound_result(T, tn, M, r)          # walks the signature as `_member_for_set` does
    while T isa UnionAll
        v = T.var
        if v.ub === M || (v.ub isa DataType && v.ub.name === tn)
            r isa TypeVar || (r = ccall(:jl_instantiate_type_in_env, Any, (Any, Any, Ptr{Any}), r, T, Ref{Any}(M)))
            T = ccall(:jl_instantiate_type_in_env, Any, (Any, Any, Ptr{Any}), T.body, T, Ref{Any}(M))
        else
            T = T.body
        end
    end
    return r isa TypeVar ? Any : r
end
Core.eval(TW, Meta.parse(new))
say("TraitWorld._declared_set_problems(Base.Equatable, P1m.P1{Float64})"); say("TraitWorld._declared_set_problems(Base.Equatable, Int)"); say("D1.h(1)")
mod("P2m", "export P2\nstruct P2{E}\n    a::Int\n    e::E\nend\nfunction Base.:(==)(p::P2{E}, q::P2{E})::Bool where {E}\n    return p.a == q.a\nend\n@implement Base.Equatable P2{E} where {E}\n")
mod("D2", "using ..A1, ..P2m\nexport h\nfunction h(a::Int)::Int\n    return g(P2(a, 2.5)).n\nend"); say("D2.h(1)")
