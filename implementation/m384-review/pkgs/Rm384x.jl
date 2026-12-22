# A method whose instances all have a type with no hash, one of them at a stand-in: the list has Julia's shared empty
# memory for its index, which no image of a package holds (on `next` the pruning then writes before the queue's start).
module Rm384x
struct S end
get(ENV, "PM384_NONE", "") == "1" || ccall(:jl_set_standin, Cvoid, (Any,), S)
inst(f, @nospecialize(A)) = (m = only(methods(f)); Base.specialize_method(m, Tuple{typeof(f),A}, Core.svec()))
nohash(x) = 1
inst(nohash, Union{Int8,Int16}); inst(nohash, Union{S,Int8}); inst(nohash, Union{Float32,String})
end
