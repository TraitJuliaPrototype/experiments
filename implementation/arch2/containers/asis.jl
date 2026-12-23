# E-944, step 1: DataStructures' accumulator and heaps as they stand, in a checked module
module DataStructures
using TraitWorld; @warn_not_fully_typed @trait_module
using Base: lt, Ordering, ForwardOrdering, Forward, ReverseOrdering, Reverse
export Accumulator, counter, reset!, inc!, dec!
export AbstractHeap, extract_all!, extract_all_rev!
export BinaryHeap, BinaryMinHeap, BinaryMaxHeap, nlargest, nsmallest
export heapify!, heapify, heappop!, heappush!, isheap
public nextreme, FasterForward, FasterReverse, MultiplicityException
include(joinpath(Main.DS, "src/accumulator.jl"))
include(joinpath(Main.DS, "src/heaps.jl"))
end
