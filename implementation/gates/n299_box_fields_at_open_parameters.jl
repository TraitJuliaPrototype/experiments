# Gate (stage ode, E-987, finding 917; traits §3.3, §14.1): a declared field of a box, `x.u` at `x::View{U, T}`, read and written where the trait's
# parameters are open: its type is the declaration's, in those parameters. A field not declared, a write to a `@const` one and a write of
# another type are refused.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n299_box_fields_at_open_parameters.jl
include("ode_programs.jl")
const VIEW = """
export View, state_of, at, stop!, late!, half!, keep!
@trait View{U, T} begin
    @const u::U
    t::T
    done::Bool
    dt::Float64
    last::Union{Nothing, T}
end
"""
right("read and written", ["W" => VIEW * """
state_of(x::View{U, T}) where {U, T} = x.u
at(x::View{U, T}, v::Vector{T}) where {U, T} = (v[1] = x.t; nothing)
stop!(x::View{U, T}) where {U, T} = (x.done = true; nothing)
late!(x::View{U, T}, t::T) where {U, T} = (x.t = t; x.last = t; nothing)
half!(x::View{U, T}) where {U, T} = (x.dt = 1; x.dt / 2)
keep!(x::View{U, T}, v::Vector{T}) where {U, T} = (l = x.last; l === nothing || push!(v, l); nothing)
""", "M" => """
export I
mutable struct I; const u::Vector{Int}; t::Float32; done::Bool; dt::Float64; last::Union{Nothing, Float32}; end
@implement View{Vector{Int}, Float32} I
"""], "let i = I([7], 1.0f0, false, 0.0, nothing), v = [0.0f0]
    at(i, v); stop!(i); late!(i, 2.0f0); keep!(i, v)
    state_of(i) == [7] && v == [1.0f0, 2.0f0] && i.done && i.t == 2.0f0 && half!(i) == 0.5
end")
prog(b) = ["W" => VIEW * b]
wrong("a field of open type added to a number", "W", r"\+", prog("state_of(x::View{U, T}) where {U, T} = x.t + 1"))
wrong("a field not declared", "W", r"nofield", prog("state_of(x::View{U, T}) where {U, T} = x.nofield"))
wrong("a write to a constant field", "W", r"const", prog("late!(x::View{U, T}, u::U) where {U, T} = (x.u = u; nothing)"))
wrong("a write of another parameter's type", "W", r"convert", prog("late!(x::View{U, T}, u::U) where {U, T} = (x.t = u; nothing)"))
wrong("a write of a text", "W", r"convert", prog("stop!(x::View{U, T}) where {U, T} = (x.dt = \"a\"; nothing)"))
wrong("the union taken for its variable", "W", r"push!|convert|Nothing", prog("keep!(x::View{U, T}, v::Vector{T}) where {U, T} = (push!(v, x.last); nothing)"))
done("n299_box_fields_at_open_parameters")
