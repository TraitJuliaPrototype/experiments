# Gate (compiler §5.5, §4.9; finding 368): what dispatch's state leaves out because one method covers another holds when a
# membership ends. A method covered only through `S <: X` is guarded beside the one at X; a method defined at S while S is
# in X lowers an entry whose guard is at X; and `Tuple{Union{X, S}}` is no `Tuple{X}` while S is in X. So a method's
# variable that `Vector{T}` fixes at X is X, not `Union{X, S}`, beside an argument at the member S.
#     julia --project=<TraitWorld> n197_cover_can_end.jl
# project: TraitWorld
using TraitWorld, Test
@trait X197
struct S197 end; @implement X197 S197
struct T197 end; @implement X197 T197
struct U197 end; @implement X197 U197
call(f, a...) = Base.invokelatest(f, a...)
c(x::Union{Int,String}, y::Union{X197,S197}) = 4; c(x::Int, @nospecialize(y::X197)) = 2; c(x, @nospecialize(y)) = 3
a(@nospecialize(x::X197)) = 2; a(@nospecialize(x)) = 3
@test Tuple{X197} !== Tuple{Union{X197,U197}}
@test Tuple{Union{X197,U197}}.parameters[1] isa Union
t1(::Vector{T}, ::T) where {T} = Vector{T}; t2(::T, ::Vector{T}) where {T} = Vector{T}
t3(::Type{Vector{T}}, ::Type{Vector{U}}) where {T,U<:T} = Vector{T}; t4(::Type{Vector{U}}, ::Type{Vector{T}}) where {T,U<:T} = Vector{T}
@test call(t1, X197[], S197()) === call(t2, S197(), X197[]) === Vector{X197}
@test call(t3, Vector{X197}, Vector{S197}) === call(t4, Vector{S197}, Vector{X197}) === Vector{X197}
@test push!(X197[], S197()) isa Vector{X197}
@test call(c, 1, "s") == 3 && call(c, 1, S197()) == 2
@test call(a, "s") == 3
a(x::T197) = 5
@test call(a, "s") == 3
delete_membership(X197, S197); delete_membership(X197, T197)
@test call(c, 1, S197()) == 4 && call(c, 1, U197()) == 2 && call(c, 1, 'c') == 3
@test call(a, T197()) == 5 && call(a, U197()) == 2 && call(a, 'c') == 3
println("n197_cover_can_end: OK")
