# Gate (compiler §7.5, §7.6; GT-40's decision, the review of 2026-12-11, item 1): a closed build reads Base's declared
# signatures in plain code too, and a member by use whose method's result is disjoint from the declaration is known
# when the program is built: the build refuses it, and names the method's call, its result and the declaration
# (`write(io::IO, ::UInt8)::Int`, base/declared.jl). Checked with the build's own check run in the session
# (`fully_typed(main, (Vector{String},))`, compiler §2.7: its refusals are a trimmed build's).
# - ProgOdd: a stream `OddIO` whose `write` returns a `UInt` reaches a place typed `IO`: refused, named.
# - ProgFwd: a stream that forwards `write` to a field typed `IO` is only wider (`Any` in plain code): no such refusal;
#   its branches assert the declared result.
# - ProgWide: a stream whose `write` the build cannot type (`Any`): the build asserts it and names it (`asserted`; a
#   trimmed build prints it, gate n99; the review of 2026-12-11, §4).
# - In the session both programs run as plain Julia: the plain caller returns the stream's own value.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n89_declared_disjoint.jl
using Test, TraitWorld

module ProgOdd
struct OddIO <: IO end
Base.write(::OddIO, ::UInt8) = UInt(1)          # outside write(io::IO, ::UInt8)::Int (reported here, rule 10)
struct Holder; io::IO; end
function main(args::Vector{String})
    h = Holder(isempty(args) ? stdout : OddIO())
    n = write(h.io, 0x01)
    return n % Int
end
end
module ProgFwd
struct Fwd <: IO; inner::IO; end
Base.write(w::Fwd, b::UInt8) = write(w.inner, b)  # wider: the inner stream's own result
struct Holder; io::IO; end
function main(args::Vector{String})
    h = Holder(isempty(args) ? stdout : Fwd(IOBuffer()))
    n = write(h.io, 0x01)
    return n % Int
end
end

module ProgWide
struct Wide <: IO end
Base.write(::Wide, b::UInt8) = Base.inferencebarrier(1)
struct Holder; io::IO; end
function main(args::Vector{String})
    h = Holder(isempty(args) ? stdout : Wide())
    n = write(h.io, 0x01)
    return n % Int
end
end

rp = fully_typed(ProgOdd.main, (Vector{String},))
println("ProgOdd: refusals ", length(rp.refusals))
foreach(x -> println("    ", first(x, 300)), rp.refusals)
named = filter(x -> occursin("outside the declared result", x), rp.refusals)
@test length(named) >= 1
@test any(x -> occursin("write(::$(ProgOdd.OddIO), ::UInt8)", x) || occursin("write(::Main.ProgOdd.OddIO, ::UInt8)", x), named)
@test any(x -> occursin("UInt64", x) && occursin("Int64", x) && occursin("write(::IO, ::UInt8)", x), named)
@test !isfullytyped(rp)

rf = fully_typed(ProgFwd.main, (Vector{String},))
println("ProgFwd: refusals ", length(rf.refusals))
foreach(x -> println("    ", first(x, 300)), rf.refusals)
@test !any(x -> occursin("outside the declared result", x), rf.refusals)
rw = fully_typed(ProgWide.main, (Vector{String},))
println("ProgWide: refusals ", length(rw.refusals), ", asserted ", length(rw.asserted))
foreach(x -> println("    ", first(x, 300)), rw.asserted)
@test isempty(rw.refusals)
@test any(x -> occursin("Wide", x) && occursin("write", x) && occursin("cannot show within Int64", x), rw.asserted)
@test !any(x -> occursin("OddIO", x), rp.asserted)          # a disjoint member is refused, not asserted

# the session: plain Julia
@test ProgOdd.main(["x"]) == 1
@test ProgFwd.main(["x"]) == 1
println("n89_declared_disjoint: OK")
