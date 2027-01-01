# chk1, gate n253: a later package that adds methods of its own type to each function assumed
module ALater
import APlain
struct My <: AbstractFloat; x::Float64; end
Base.circshift!(v::Vector{My}, n::Integer) = v
Base.permute!(v::Vector{My}, p::AbstractVector) = v
Base.step(r::StepRangeLen{My}) = My(1.0)
APlain.mag(x::My) = My(abs(x.x))
end
