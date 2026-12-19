# fc1-review p2 (E-613): open issue 287's flags against the build's inliner, per kind of case result.
# Each program writes through an `IO` field (Base's `write(io::IO, ::UInt8)::Int`, an operation's split in a closed
# build); the member's method returns `Union{Int,String}` at its signature, and "one" (disjoint from Int) where the byte
# is the constant 0x01:
#   Semi:  a struct with a field, the method foldable: semi-concrete evaluation (`SemiConcreteResult`)
#   Prop:  the method has a side effect: constant propagation (`ConstPropResult`)
#   Conc:  a singleton, the method foldable, every argument constant: concrete evaluation (`ConcreteResult`)
#   Wide:  the byte not constant: the instance's result only
# For each: what the build's check names (verifier: asserted / disjoint at frame and statement), what the record flags
# there, and the kind of the case's result in the call's info.
#     julia --project=<TraitWorld> p2_split.jl
using TraitWorld
const CC = Base.Compiler
println("# p2: julia ", Base.GIT_VERSION_INFO.commit_short)
const G = Ref(0)
module PSemi
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module PProp
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = (Main.G[] += 1; b == 0x01 ? "one" : s.x)
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, 0x01) % Int)
end
module PConc
struct S <: IO end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : 1
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S()); write(h.io, 0x01) % Int)
end
module PWide
struct S <: IO; x::Int; end
Base.write(s::S, b::UInt8) = b == 0x01 ? "one" : s.x
struct Holder; io::IO; end
main(args::Vector{String}) = (h = Holder(isempty(args) ? stdout : S(length(args))); write(h.io, UInt8(length(args))) % Int)
end

inst(f, T...) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T...}, 1, Base.get_world_counter()))::Core.MethodMatch)
const HAS = isdefined(CC, :CRF_ASSERTED)
function checked(mainf)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    errors, _ = CC.closed_check(Any[inst(mainf, Vector{String})], world, nothing; keep)
    named = Set{Any}()
    for (warn, e) in errors
        site = e isa CC.TrimVerifier.DeclaredWider ? e.site : e isa CC.TrimVerifier.CallMissing ? e : nothing
        site === nothing && continue
        disj = site isa CC.TrimVerifier.CallMissing && (st = site.codeinfo.code[site.stmtidx]; Meta.isexpr(st, :invoke) &&
               CC.TrimVerifier.verify_is_declared_disjoint(st.args[1]))
        cls = e isa CC.TrimVerifier.DeclaredWider ? :asserted : disj ? :disjoint : nothing
        cls === nothing && continue
        fmi = nothing; fpc = 0
        for (def, pc) in CC.TrimVerifier.shadow_written_frames(site.codeinfo.debuginfo, site.stmtidx)
            m = CC.TrimVerifier.shadow_frame_mi(def)
            m === nothing || (fmi = m; fpc = pc)
        end
        push!(named, (fmi, fpc, cls))
    end
    flagged = Set{Any}(); kinds = Any[]
    work = Any[]; seen = IdSet{Any}()
    for ci in keep.codes
        r = CC.call_record(ci); r === nothing || push!(work, r)
    end
    while !isempty(work)
        r = pop!(work); r in seen && continue; push!(seen, r)
        for row in r.rows
            if HAS
                row.flags & CC.CRF_ASSERTED != 0 && push!(flagged, (r.mi, Int(row.pc), :asserted))
                row.flags & CC.CRF_DISJOINT != 0 && push!(flagged, (r.mi, Int(row.pc), :disjoint))
            end
            row.frames === nothing || append!(work, row.frames)
        end
    end
    CC.closed_drop!(keep, world)
    return named, flagged
end
# the kind of the case result inference makes for the member's call with the constant byte (a session's inference of a
# caller at the member's type; the check's split infers each branch at the member's type the same way)
function case_kind(S, byte)
    f = byte ? (io -> write(io, 0x01)) : (io -> write(io, UInt8(length(string(io)))))
    ir, _ = only(Base.code_ircode_by_type(Tuple{typeof(f), S}; optimize_until = "CC: CONVERT"))
    out = String[]
    for i in 1:length(ir.stmts)
        info = ir.stmts[i][:info]
        info isa CC.ConstCallInfo && append!(out, [string(nameof(typeof(r))) for r in info.results])
        info isa CC.MethodMatchInfo && push!(out, "no constant (instance)")
    end
    return join(out, ",")
end
for (name, mainf) in (("Semi", PSemi.main), ("Prop", PProp.main), ("Conc", PConc.main), ("Wide", PWide.main))
    named, flagged = try checked(mainf) catch err; println(name, ": check failed: ", first(sprint(showerror, err), 300)); continue end
    missing = setdiff(named, flagged)
    S = getglobal(parentmodule(mainf), :S)
    k = try case_kind(S, name != "Wide") catch err; "?" end
    println(name, " (", k, ")", ": the build names ", sort!([string(x[1].def.name, "@", x[2], " ", x[3]) for x in named]),
            " | the record flags ", sort!([string(x[1].def.name, "@", x[2], " ", x[3]) for x in flagged]),
            " | named, not flagged: ", sort!([string(x[1].def.name, "@", x[2], " ", x[3]) for x in missing]))
end
println("p2: done")
