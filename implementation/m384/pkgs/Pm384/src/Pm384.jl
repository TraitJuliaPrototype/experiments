# A plain package whose image leaves out instances at a stand-in (`jl_set_standin`, what the library's check makes),
# one method per shape of the pruned list. With PM384_NONE=1 the type is no stand-in: the control.
module Pm384
struct S end
get(ENV, "PM384_NONE", "") == "1" || ccall(:jl_set_standin, Cvoid, (Any,), S)

# the instance of `f` at an argument of type `A`
inst(f, @nospecialize(A)) = (m = only(methods(f)); Base.specialize_method(m, Tuple{typeof(f),A}, Core.svec()))
# a type with a `Union` in it has no hash (jltypes.c, `typekey_hash`)
const N1 = Union{Int8,Int16}
const N2 = Vector{Union{Int8,String}}                    # (a hash again: the `Union` is one level down)
const NS = Union{S,Int8}                                # and a stand-in
for f in (:hashed, :one, :mixed, :nohash, :onenohash, :none, :single, :many)
    @eval $f(x) = $(QuoteNode(f))
end
inst(hashed, Int); inst(hashed, S); inst(hashed, String); inst(hashed, Vector{S})
inst(one, Int); inst(one, S)
inst(mixed, S); inst(mixed, Int); inst(mixed, N1); inst(mixed, NS); inst(mixed, String); inst(mixed, N2)
inst(nohash, N1); inst(nohash, NS); inst(nohash, N2)
inst(onenohash, N1); inst(onenohash, S)
inst(none, S); inst(none, Vector{S})
inst(single, S)
for T in (Int8, Int16, Int32, Int64, UInt8, UInt16, UInt32, UInt64, S, Float32, Float64, Char)
    inst(many, T); inst(many, Vector{T}); inst(many, Union{T,Symbol})
end
# methods with 16 to 32 kept instances: their index is nearly full, so that the next insertions make it grow
for k in 16:32
    f = Symbol(:grow, k); @eval $f(x) = $k
    for i in 1:k; inst(getfield(@__MODULE__, f), Val{i}); end
    inst(getfield(@__MODULE__, f), S)
end

# a caller compiled into the image, and its callee, which has an instance at a stand-in too
@noinline callee(x) = 1
caller(x::Int) = callee(x) + 0
precompile(caller, (Int,)); inst(callee, S)
end
