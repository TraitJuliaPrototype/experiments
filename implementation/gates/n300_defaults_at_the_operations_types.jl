# Gate (stage ode, E-987, finding 918; traits §5.6, §14.1): a trait's default body is read at the types the operation declares, those in the trait's
# parameters too: `jac!(m::Model{T}, J::Matrix{T}) = …`. A default that asks more of `T` than the trait states is refused.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n300_defaults_at_the_operations_types.jl
include(joinpath(@__DIR__, "..", "ode", "programs.jl"))
right("arguments at the parameters", ["W" => """
export Model, fill_all!, put!, rate, View, told, tell
@trait View{T} begin; tell(v::View{T})::T; end
put!(m, J::Matrix{T}, x::T) where {T} = (J[1, 1] = x; nothing)
@trait Model{T} begin
    rate(m::Model{T})::T
    fill_all!(m::Model{T}, J::Matrix{T}, u::Vector{T})::Nothing = put!(m, J, u[1])
    told(m::Model{T}, v::Dynamic{View{T}})::T = tell(v)
end
""", "M" => """
export Lin, Vw
struct Lin; end
@implement Model{Float32} Lin begin; rate(m) = 1.0f0; end
struct Vw; end
@implement View{Float32} Vw begin; tell(v) = 3.0f0; end
"""], "let J = zeros(Float32, 1, 1)
    fill_all!(Lin(), J, Float32[4]); J[1, 1] == 4.0f0 && told(Lin(), Dynamic{View{Float32}}(Vw())) == 3.0f0
end")
prog(b) = ["W" => "export Model, fill_all!\n" * b]
wrong("arithmetic the trait does not state of `T`", "W", r"\+", prog("""
@trait Model{T} begin
    rate(m::Model{T})::T
    fill_all!(m::Model{T}, J::Matrix{T}, u::Vector{T})::Nothing = (J[1, 1] = u[1] + u[1]; nothing)
end"""))
wrong("a helper at another type", "W", r"put!", prog("""
put!(J::Matrix{Float64}, x) = nothing
@trait Model{T} begin
    rate(m::Model{T})::T
    fill_all!(m::Model{T}, J::Matrix{T}, u::Vector{T})::Nothing = put!(J, u[1])
end"""))
wrong("an argument stated without a type", "W", r"length|no method", prog("""
@trait Model{T} begin
    rate(m::Model{T})::T
    fill_all!(m::Model{T}, J)::Int = length(J)
end"""))
done("n300_defaults_at_the_operations_types")
