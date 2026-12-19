# project: TraitWorld
# Gate (compiler §7.2, C-193; facts §2.1, G1): a session asserts an inlined branch of a split whose result is not known
# to be the operation's declared result, also where the branch's body has more than one return. A session inlines a
# branch whose body is a leaf; the value that joins its returns is typed by the join of the returns, not by the declared
# result, which is a promise about the call, checked after it. A trait's member reaches this where its check does not
# infer its result at the call's types (traits §5.10): a further argument declared abstract (a), an operation's own
# `where` variable (b); (c) one return outside, the control. A function known only as `Callable{A, S}` (d) is no split
# in a session: its call is checked as a box's (compiler §7.4), the control for the same body.
# Each call raises `TypeError` or returns plain Julia's value (the member's own, by the dynamic call), never a value
# outside the declared result and never another value; each caller's optimized code joins no value of a type disjoint
# from the φ's.
using TraitWorld

@trait Meas117 begin
    mst117(x::Meas117, s)::Float64                    # (a) a further argument declared abstract
end
struct MA117 end
mst117(::MA117, s) = s > 0 ? 1 : 2.0                 # a leaf with two returns; 1 is outside Float64
@implement Meas117 MA117
struct MC117 end
mst117(::MC117, s) = 1                               # (c) one return outside
@implement Meas117 MC117
@trait OW117 begin
    owop117(x::OW117, d::D)::Union{Float64, D} where {D}   # (b) an operation's own `where` variable
end
struct OWB117 end
owop117(::OWB117, d) = d > 0 ? "s" : 1.0             # "s" is outside Union{Float64, Int64}
@implement OW117 OWB117
const CF117 = Callable{Tuple{Float64}, Float64}

opa(v::Vector{Meas117}, x::Float64) = mst117(v[1], x)
opa2(v::Vector{Meas117}, x::Float64) = mst117(v[1], x) + 0.5
opb(v::Vector{OW117}, d::Int) = owop117(v[1], d)
opc(v::Vector{Meas117}, x::Float64) = mst117(v[1], x)
opd(v::Vector{CF117}, x::Float64) = v[1](x)

# the type of a φ's incoming value in optimized code
function valtype(src, v)
    v isa Core.SSAValue && return Base.Compiler.widenconst(src.ssavaluetypes[v.id])
    v isa Core.Argument && return Base.Compiler.widenconst(src.slottypes[v.n])
    v isa QuoteNode && return Core.Typeof(v.value)
    v isa GlobalRef && return isconst(v.mod, v.name) ? Core.Typeof(getglobal(v.mod, v.name)) : Any
    return Core.Typeof(v)
end
# the φs of a caller's optimized code that join a value of a type disjoint from the φ's
function disjoint_phis(f, T)
    src, _ = only(Base.code_typed(f, T; optimize = true))
    out = Any[]
    for (i, st) in enumerate(src.code)
        st isa Core.PhiNode || continue
        PT = Base.Compiler.widenconst(src.ssavaluetypes[i])
        for k in 1:length(st.values)
            isassigned(st.values, k) || continue
            vt = valtype(src, st.values[k])
            Base.Compiler.hasintersect(vt, PT) || push!(out, (i, PT, st.values[k], vt))
        end
    end
    return out
end
# the call's verdict: `:checked` (TypeError), `:plain` (plain Julia's value), or what it returned
function verdict(f, args, plain)
    r = try Base.invokelatest(f, args...) catch e; e end
    r isa TypeError && return :checked
    r isa Exception && return r
    return isequal(r, plain) && typeof(r) === typeof(plain) ? :plain : r
end

cases = (
    ("(a)", opa,  (Vector{Meas117}, Float64), (Meas117[MA117()], 1.0),  mst117(MA117(), 1.0)),
    ("(a)", opa,  (Vector{Meas117}, Float64), (Meas117[MA117()], -1.0), mst117(MA117(), -1.0)),
    ("(a)", opa2, (Vector{Meas117}, Float64), (Meas117[MA117()], 1.0),  mst117(MA117(), 1.0) + 0.5),
    ("(b)", opb,  (Vector{OW117}, Int),       (OW117[OWB117()], 1),     owop117(OWB117(), 1)),
    ("(c)", opc,  (Vector{Meas117}, Float64), (Meas117[MC117()], 1.0),  mst117(MC117(), 1.0)),
    ("(d)", opd,  (Vector{CF117}, Float64),   (CF117[x -> x > 0 ? 1 : 2.0], 1.0), 1),
)
for (name, f, T, args, plain) in cases
    v = verdict(f, args, plain)
    println(name, " ", f, args[2:end], ": ", v)
    @assert v === :checked || v === :plain "$name $f: TypeError or plain Julia's value $(repr(plain)), not $(repr(v)) :: $(typeof(v))"
    d = disjoint_phis(f, T)
    @assert isempty(d) "$name $f: a φ joins a value of a type disjoint from its own: $d"
end
# (the branch inside the declaration returns the member's own value)
@assert opa(Meas117[MA117()], -1.0) === 2.0
println("n117_inlined_branch_checked: OK")
