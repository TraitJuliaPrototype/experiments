__precompile__(false)
module SrcPkg
struct Torch; x::Int; end
Base.show(io::IO, l::Torch) = l.x
end
