# F6A (the Fable review of 2026-12-11, finding 6, probes V1 to V8): no false refusal. A generic method that compares
# (at a variable bounded by `Base.Equatable`, and by `isequal` at an unbounded one), hashes and prints a value of its
# variable passes the package check: a declared signature with an untyped argument takes a value of an unbounded
# variable, the call has the declared result (traits §14.3). A program at `Int` and at `String` passes.
(id = "F6A", way = "no false refusal: a generic method that compares, hashes and prints", finding = "6 (V3, V5, V6, V8)", expect = :pass,
 package = raw"""
module MR_PF6A
using TraitWorld
@enforce_fully_typed @trait_module
export countsame, digest, describe
function countsame(v::Vector{T}, x::T)::Int where {T <: Base.Equatable}
    n = 0
    for y in v
        y == x && (n += 1)
    end
    return n
end
function digest(v::Vector{T})::UInt where {T}
    h = UInt(0)
    for y in v
        h = hash(y, h)
    end
    return h
end
function describe(io::IO, v::Vector{T})::Nothing where {T}
    print(io, repr(v[1]), isequal(v[1], v[end]) ? " (ends alike) " : " ")
    show(io, v[end])
    return nothing
end
end
""",
 program = raw"""
module MR_ProgF6A
using ..MR_PF6A
function main(args::Vector{String})
    io = IOBuffer()
    describe(io, args); describe(io, [1, 2])
    return countsame([1, 2, 1], length(args)) + countsame(args, "x") + Int(digest(args) % 7) + Int(digest([1.5]) % 7)
end
end
""",
 check = (:fully_typed, :MR_ProgF6A))
