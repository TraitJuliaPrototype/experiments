# The review of stage c192, probe r1: a session's split at a declared result, at shapes q1 did not cover. Each shape: the
# caller's optimized code (its φs and checks), the call's verdict ("checked": TypeError; "plain": plain Julia's value, the
# member called as itself; "WRONG": anything else), and the phi scan of the caller's code (disjoint and wider sites).
#   (e) a constant's frame: the branch's body inlined from constant propagation, two returns left (1, 2.0) under ::Float64
#   (f) two returns and a throw on a third path, under ::Float64
#   (g) two returns within the declared result (1, 2.0 under ::Real): no check wanted; the φ typed by the returns
#   (h) an argument returned on one path (s::Int, or 2.0) under ::Float64
#   (i) a nested operation: the member's body calls another operation (not a leaf: a branch through the pointer)
#   (j) plain code's split at `IO` (declared result `Any`): the value and the φ's type
#     julia --project=<TraitWorld> r1_session.jl
using TraitWorld
include(joinpath(@__DIR__, "..", "c192", "scan", "phiscan.jl"))
println("# r1: julia ", Base.GIT_VERSION_INFO.commit_short)

@trait CPT begin
    cpop(x::CPT, s, k)::Float64
end
struct MCP end
cpop(::MCP, s, k) = k == 1 ? (s > 0 ? 1 : 2.0) : "x"       # with k = 1 constant: two returns, 1 outside Float64
@implement CPT MCP
ope(v::Vector{CPT}, s::Float64) = cpop(v[1], s, 1)

@trait THT begin
    thop(x::THT, s)::Float64
end
struct MTH end
thop(::MTH, s) = s > 1 ? 1 : s > 0 ? 2.0 : throw(s)          # two returns and a throw
@implement THT MTH
opf(v::Vector{THT}, s::Float64) = thop(v[1], s)

@trait WIT begin
    wop(x::WIT, s)::Real
end
struct MWI end
wop(::MWI, s) = s > 0 ? 1 : 2.0                               # both within Real
@implement WIT MWI
opg(v::Vector{WIT}, s::Float64) = wop(v[1], s)

@trait ART begin
    arop(x::ART, s)::Float64
end
struct MAR end
arop(::MAR, s) = s > 0 ? s : 2.0                              # the argument returned
@implement ART MAR
oph(v::Vector{ART}, s::Int) = arop(v[1], s)

@trait INN begin
    inop(x::INN, s)::Real
end
struct MIN end
inop(::MIN, s) = s > 0 ? 1 : 2.0
@implement INN MIN
@trait OUT begin
    outop(x::OUT, s)::Float64
end
struct MOU; i::INN; end
outop(o::MOU, s) = s > 1 ? inop(o.i, s) : 3.0                # nested: Real or 3.0 under Float64
@implement OUT MOU
opi(v::Vector{OUT}, s::Float64) = outop(v[1], s)

struct PIO <: IO; x::Int; end
Base.flush(p::PIO) = p.x > 0 ? 1 : nothing                    # plain code: two returns at `IO`'s `flush`
opj(io::IO) = flush(io)

function show_code(f, T)
    src, rt = only(Base.code_typed(f, T; optimize = true))
    println("  code of ", f, T, " (", rt, "):")
    for (i, st) in enumerate(src.code)
        s = string(st)
        (st isa Core.PhiNode || occursin("typeassert", s) || occursin("_SplitTarget", s) || occursin("return", s)) || continue
        println("    ", i, ": ", first(s, 150), " :: ", src.ssavaluetypes[i])
    end
    sites = filter(x -> x[5] === :disjoint || x[5] === :wider, PhiScan.scan_code(src))
    println("  phi sites (disjoint, wider): ", length(sites), isempty(sites) ? "" : " $sites")
    return length(sites)
end
function verdict(name, f, args, plain)
    r = try Base.invokelatest(f, args...) catch e; e end
    v = r isa TypeError ? "checked" : r isa Exception ? "error $(typeof(r))" :
        (isequal(r, plain) && typeof(r) === typeof(plain)) ? "plain" : "WRONG"
    println("  ", name, " ", f, args[2:end], ": ", v, " (", r isa Exception ? first(sprint(showerror, r), 100) : repr(r),
            "; plain Julia ", repr(plain), ")")
    flush(stdout)
    return v
end
V = String[]; S = Int[]
println("(e) a constant's frame"); push!(S, show_code(ope, (Vector{CPT}, Float64)))
push!(V, verdict("(e)", ope, (CPT[MCP()], 1.0), cpop(MCP(), 1.0, 1)))
push!(V, verdict("(e)", ope, (CPT[MCP()], -1.0), cpop(MCP(), -1.0, 1)))
println("(f) two returns and a throw"); push!(S, show_code(opf, (Vector{THT}, Float64)))
push!(V, verdict("(f)", opf, (THT[MTH()], 2.0), thop(MTH(), 2.0)))
push!(V, verdict("(f)", opf, (THT[MTH()], 0.5), thop(MTH(), 0.5)))
println("(g) within the declared result"); push!(S, show_code(opg, (Vector{WIT}, Float64)))
push!(V, verdict("(g)", opg, (WIT[MWI()], 1.0), wop(MWI(), 1.0)))
push!(V, verdict("(g)", opg, (WIT[MWI()], -1.0), wop(MWI(), -1.0)))
println("(h) an argument returned"); push!(S, show_code(oph, (Vector{ART}, Int)))
push!(V, verdict("(h)", oph, (ART[MAR()], 3), arop(MAR(), 3)))
push!(V, verdict("(h)", oph, (ART[MAR()], -3), arop(MAR(), -3)))
println("(i) nested"); push!(S, show_code(opi, (Vector{OUT}, Float64)))
push!(V, verdict("(i)", opi, (OUT[MOU(MIN())], 2.0), outop(MOU(MIN()), 2.0)))
push!(V, verdict("(i)", opi, (OUT[MOU(MIN())], 0.5), outop(MOU(MIN()), 0.5)))
println("(j) plain code at IO"); push!(S, show_code(opj, (IO,)))
push!(V, verdict("(j)", opj, (PIO(1),), flush(PIO(1))))
push!(V, verdict("(j)", opj, (PIO(0),), flush(PIO(0))))
println("r1 verdicts: ", join(V, ", "), "; phi sites ", S)
println("r1: ", any(v -> v == "WRONG" || startswith(v, "error"), V) || any(>(0), S) ? "HOLE" : "OK")
