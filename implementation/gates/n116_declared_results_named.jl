# project: TraitWorld
# Gate (open issue 287; compiler §7.6, §3.4): the record names the results a closed build asserts or refuses. A row of an
# operation's split in a closed build is flagged `CRF_ASSERTED` where a branch's result is wider than the operation's
# declared result (the build's branch is `Core._declared_wider`, a warning every build names) and `CRF_DISJOINT` where it
# is disjoint (`Core._declared_disjoint`, refused where the program asks), as the build's inliner decides each case.
# Gate n89's shapes, checked by the build's own check (`Compiler.closed_check`): every asserted or disjoint result the
# verifier names lies at a flagged row of the record (the frame and the statement of the code as written).
using TraitWorld
const CC = Base.Compiler

module ProgOdd116
struct OddIO <: IO end
Base.write(::OddIO, ::UInt8) = UInt(1)          # disjoint from write(io::IO, ::UInt8)::Int
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : OddIO()); write(h.io, 0x01) % Int)
end
module ProgWide116
struct Wide <: IO end
Base.write(::Wide, b::UInt8) = Base.inferencebarrier(1)   # wider: Any
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : Wide()); write(h.io, 0x01) % Int)
end
module ProgFine116
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : IOBuffer()); write(h.io, 0x01) % Int)
end

inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
# the check: the verifier's asserted and disjoint results by (frame, statement), and the record's flagged rows
function checked(mainf)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[inst(mainf, Vector{String})], world, nothing; keep)
    named = Set{Any}()
    for (warn, e) in errors
        site = e isa CC.TrimVerifier.DeclaredWider ? e.site : e isa CC.TrimVerifier.CallMissing ? e : nothing
        site === nothing && continue
        cls = e isa CC.TrimVerifier.DeclaredWider ? :asserted : CC.TrimVerifier.shadow_is_disjoint(site) ? :disjoint : nothing
        cls === nothing && continue
        fmi = nothing; fpc = 0
        for (def, pc) in CC.TrimVerifier.shadow_written_frames(site.codeinfo.debuginfo, site.stmtidx)
            m = CC.TrimVerifier.shadow_frame_mi(def)
            m === nothing || (fmi = m; fpc = pc)
        end
        push!(named, (fmi, fpc, cls))
    end
    flagged = Set{Any}()
    work = Any[]; seen = IdSet{Any}()
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing || push!(work, r)
    end
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r)
        for row in r.rows
            row.flags & CC.CRF_ASSERTED != 0 && push!(flagged, (r.mi, Int(row.pc), :asserted))
            row.flags & CC.CRF_DISJOINT != 0 && push!(flagged, (r.mi, Int(row.pc), :disjoint))
            row.frames === nothing || append!(work, row.frames)
        end
    end
    CC.closed_drop!(keep, world)
    return named, flagged
end

for (mainf, want) in ((ProgOdd116.main, :disjoint), (ProgWide116.main, :asserted), (ProgFine116.main, nothing))
    named, flagged = checked(mainf)
    if want === nothing
        @assert isempty(named) "$(parentmodule(mainf)): the build names no asserted or disjoint result: $named"
    else
        @assert any(x -> x[3] === want, named) "$(parentmodule(mainf)): the build names a $want result"
        @assert any(x -> x[3] === want, flagged) "$(parentmodule(mainf)): the record flags a $want result"
    end
    missing = setdiff(named, flagged)
    @assert isempty(missing) "$(parentmodule(mainf)): every result the build names is flagged by the record: missing $missing"
end

println("n116_declared_results_named: OK")
