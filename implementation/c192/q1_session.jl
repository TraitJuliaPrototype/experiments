# C-192 q1 (E-614): does a session inline a split's branch whose body has more than one return and type the value that
# joins them by the operation's declared result? Compiler §7.2: a session inlines a branch whose body is a leaf, and
# asserts an inlined branch whose result is not known to be the declared result. A trait's member whose method the
# check does not infer at the call's types (a further argument declared abstract, traits §5.10; an operation's own
# `where` variable) can return outside the declared result; the call through the trait must then raise `TypeError`.
# Each shape: the optimized code of the caller (the split's branch for the member), then the call's verdict:
#   "checked" (TypeError), "within" (a value of the declared result: compare it with plain Julia's answer, printed at the
#   end, since a value of the wrong bits is within the type too), or "HOLE" (a value outside the declared result reached
#   the caller under the declared type).
#     julia --project=<TraitWorld> q1_session.jl
using TraitWorld
println("# q1: julia ", Base.GIT_VERSION_INFO.commit_short)

# (a) a further argument declared abstract: the check does not infer the member's result at it
@trait Meas1 begin
    mst1(x::Meas1, s)::Float64
end
struct MA1 end
mst1(::MA1, s) = s > 0 ? 1 : 2.0          # a leaf with two returns; 1 is outside Float64
@implement Meas1 MA1
opa(v::Vector{Meas1}, x::Float64) = mst1(v[1], x)
opa2(v::Vector{Meas1}, x::Float64) = mst1(v[1], x) + 0.5

# (b) an operation's own `where` variable: the check infers at its bound, the call at the argument's type
@trait OW1 begin
    owop1(x::OW1, d::D)::Union{Float64, D} where {D}
end
struct OWB1 end
owop1(::OWB1, d) = d > 0 ? "s" : 1.0       # a leaf with two returns; "s" is outside Union{Float64, Int}
@implement OW1 OWB1
opb(v::Vector{OW1}, d::Int) = owop1(v[1], d)

# (c) the control: one return outside the declared result (a linear body: the value keeps its own type, asserted)
struct MC1 end
mst1(::MC1, s) = 1
@implement Meas1 MC1
opc(v::Vector{Meas1}, x::Float64) = mst1(v[1], x)

function show_code(f, T)
    src, rt = only(Base.code_typed(f, T; optimize = true))
    println("  code of ", f, T, " (", rt, "):")
    for (i, st) in enumerate(src.code)
        s = string(st)
        (occursin("φ", s) || occursin("isa", s) || occursin("typeassert", s) || occursin("return", s) ||
         occursin("lt_float", s) || occursin("slt_int", s)) || continue
        println("    ", i, ": ", first(s, 160), " :: ", src.ssavaluetypes[i])
    end
end
function verdict(f, args, decl)
    r = try Base.invokelatest(f, args...) catch e; e end
    v = r isa TypeError ? "checked" : r isa Exception ? "error $(typeof(r))" : (r isa decl ? "within" : "HOLE")
    println("  ", f, ": ", v, " (", r isa Exception ? first(sprint(showerror, r), 120) : repr(r), " :: ", typeof(r), ")")
    flush(stdout)
    return v
end

println("(a) further argument abstract, two returns")
show_code(opa, (Vector{Meas1}, Float64))
va = verdict(opa, (Meas1[MA1()], 1.0), Float64)
verdict(opa, (Meas1[MA1()], -1.0), Float64)
show_code(opa2, (Vector{Meas1}, Float64))
verdict(opa2, (Meas1[MA1()], 1.0), Float64)
println("(b) where variable, two returns")
show_code(opb, (Vector{OW1}, Int))
vb = verdict(opb, (OW1[OWB1()], 1), Union{Float64, Int})
println("(c) control: one return outside")
show_code(opc, (Vector{Meas1}, Float64))
vc = verdict(opc, (Meas1[MC1()], 1.0), Float64)
println("plain Julia's answers (the dynamic call): mst1(MA1(), 1.0) = ", repr(Base.invokelatest(mst1, MA1(), 1.0)),
        ", mst1(MA1(), -1.0) = ", repr(Base.invokelatest(mst1, MA1(), -1.0)), ", owop1(OWB1(), 1) = ", repr(Base.invokelatest(owop1, OWB1(), 1)))
println("inferred: opa ", Base.return_types(opa, (Vector{Meas1}, Float64)), ", opb ", Base.return_types(opb, (Vector{OW1}, Int)))
println("q1 verdicts: a ", va, ", b ", vb, ", c ", vc)
println("q1: done")
