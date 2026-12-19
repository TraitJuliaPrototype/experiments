# Review of open issue 294's rule (f294), probe p1: the boundary of `lookup_cases_settle` against Julia's inliner.
# For each shape, a caller in a fully typed mode (compiled by facts, so the session writes its record) and a plain
# caller (the record made on demand at the plain policy). Printed per shape and policy:
#   bits      the session code's (nortsite, nodyncall)
#   row       the record's row of the call: kind, flags (covering, ambiguous, sparams), number of targets
#   code      the optimized code at the code's policy: a call of the callee left (dyncall), `throw_methoderror` (raises),
#             an `invoke` of the callee (invoke), `_apply_iterate` left (apply)
#   settle    `lookup_cases_settle` on the call's info where the build has it (julia `f294`)
# Run on julia `f294` 5ea522da68 and `next` 2f63aac852: julia --startup-file=no p1.jl
# p1b (the fix, 69996fbfb2): p1's shapes and the boundary of the fix's paths: a covering abstract match inlined (S2ci),
# Base's getproperty at Any (S11, plain), the constant paths (C1 a constant-propagated result at an abstract match,
# C2 cached code with a constant result at a covering abstract match, C3 a constant result that may throw, C4 a
# concrete result), and the predicate read with the interpreter where it takes one.
const CC = Base.Compiler
const HAS = isdefined(CC, :lookup_cases_settle)

module P
Base.Experimental.@compiler_options facts=true owner_only=true
# S1 two concrete cases (the review's F2 shape)
g1(x::Int) = x + 1
g1(x::Float64) = x + 2.0
# (a side effect on a typed global: a body with no call left to dispatch that inference does not fold to a constant)
const R = Ref(0)
# S2 two abstract cases, not inlined, clean bodies
@noinline a2(x::Integer) = (R[] += 1; 1)
@noinline a2(x::AbstractFloat) = (R[] += 2; 2)
# S2n one abstract case, not inlined, clean body
@noinline a3(x::Integer) = (R[] += 1; 1)
# S2i two abstract cases, inlined, clean bodies
a2i(x::Integer) = (R[] += 1; 1)
a2i(x::AbstractFloat) = (R[] += 2; 2)
# S2c a covering lookup at one abstract match, not inlined (rule 4)
@noinline c2(x::Integer) = (R[] += 1; 1)
# S2k two concrete cases, not inlined
@noinline k2(x::Int) = (R[] += 1; 1)
@noinline k2(x::Float64) = (R[] += 2; 2)
# S3 unknown static parameters
h3(x::Int) = 1
h3(x::Vector{T}) where {T} = 2
# S4 a vararg method among the matches
v4(x::Int, ys::Int...) = 1
v4(x::Float64) = 2
# S4s a splat of unknown length (rule 1)
s4(x::Int) = 1
# S5 more matches than inference splits (4 > max_methods 3)
m5(x::Int) = 1
m5(x::Float64) = 2
m5(x::String) = 3
m5(x::Symbol) = 4
# S5b three matches (= max_methods)
t5(x::Int) = 1
t5(x::Float64) = 2
t5(x::String) = 3
# S5u a union of five, more than inference splits by union: one lookup, two matches
u5(x::Int) = 1
u5(x::Float64) = 2
# S6 ambiguous matches
am(x::Int, y) = 1
am(x, y::Int) = 2
# S7 a union part no method takes
p7(x::Int) = 1
# S8 a lone covering match with unknown static parameters in one split, the other split no method
w8(x::Vector{T}) where {T} = 1
# S8c the same match covering the whole call
w8c(x::Vector{T}) where {T} = 1
# S9 abstract, @nospecialize, not inlined
@noinline ns(@nospecialize(x::Integer)) = (R[] += 1; 1)
@noinline ns(x::Float64) = (R[] += 2; 2)
# S10 abstract, not inlined, the body itself leaves a call to dispatch (x + 1 at Integer)
@noinline d10(x::Integer) = x + 1
@noinline d10(x::AbstractFloat) = x + 2.0
# S2ci a covering abstract match, inlined, clean body
c2i(x::Integer) = (R[] += 1; 1)
# C1 an abstract match, not inlined, whose constant-propagated result is a constant
@noinline cp1(x::Integer, k::Int) = k === 1 ? 2 : (R[] += 1; 3)
@noinline cp1(x::AbstractFloat, k::Int) = k === 1 ? 4 : (R[] += 1; 5)
# C2 a covering abstract match whose code has a constant result
@noinline kk(x::Integer) = 7
# C3 an abstract match whose constant-propagated result is a constant but may throw
@noinline ct(x::Integer, k::Int) = k === 1 ? 2 : error("no")
@noinline ct(x::AbstractFloat, k::Int) = k === 1 ? 3 : error("no")
# C5 abstract matches whose constant result inference has without constants (no argument constant)
@noinline kz(x::Integer) = 7
@noinline kz(x::AbstractFloat) = 8
end
struct HasX; x::Int; end

# the callers: (name, callee, argument type, body)
const SHAPES = [
    (:S1,  :g1,  Vector{Any},                          :(P.g1(v[1]))),
    (:S2,  :a2,  Vector{Any},                          :(P.a2(v[1]))),
    (:S2n, :a3,  Vector{Any},                          :(P.a3(v[1]))),
    (:S2i, :a2i, Vector{Any},                          :(P.a2i(v[1]))),
    (:S2c, :c2,  Vector{Integer},                      :(P.c2(v[1]))),
    (:S2k, :k2,  Vector{Any},                          :(P.k2(v[1]))),
    (:S3,  :h3,  Vector{Any},                          :(P.h3(v[1]))),
    (:S4,  :v4,  Vector{Any},                          :(P.v4(v[1]))),
    (:S4s, :s4,  Vector{Any},                          :(P.s4(v...))),
    (:S5,  :m5,  Vector{Any},                          :(P.m5(v[1]))),
    (:S5b, :t5,  Vector{Any},                          :(P.t5(v[1]))),
    (:S5u, :u5,  Vector{Union{Int,Float64,String,Symbol,Char}}, :(P.u5(v[1]))),
    (:S6,  :am,  Vector{Any},                          :(P.am(v[1], v[2]))),
    (:S7,  :p7,  Vector{Union{Int,String}},            :(P.p7(v[1]))),
    (:S8,  :w8,  Vector{Union{Vector,String}},         :(P.w8(v[1]))),
    (:S8c, :w8c, Vector{Vector},                       :(P.w8c(v[1]))),
    (:S9,  :ns,  Vector{Any},                          :(P.ns(v[1]))),
    (:S10, :d10, Vector{Any},                          :(P.d10(v[1]))),
    (:S2ci, :c2i, Vector{Integer},                     :(P.c2i(v[1]))),
    (:C1,  :cp1, Vector{Any},                          :(P.cp1(v[1], 1))),
    (:C2,  :kk,  Vector{Integer},                      :(P.kk(v[1]))),
    (:C3,  :ct,  Vector{Any},                          :(P.ct(v[1], 1))),
    (:C5,  :kz,  Vector{Any},                          :(P.kz(v[1]))),
]

for (name, callee, T, body) in SHAPES
    ft = Symbol("ft_", name); pl = Symbol("pl_", name)
    eval(Base.pushmeta!(:($ft(v::$T) = $body), :fully_typed_warn))
    eval(:($pl(v::$T) = $body))
    @assert Base.invokelatest(precompile, Base.invokelatest(getglobal, Main, ft), (T,))
    @assert Base.invokelatest(precompile, Base.invokelatest(getglobal, Main, pl), (T,))
end

instance(f, T) = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), T}, 1, Base.get_world_counter()))::Core.MethodMatch)
function code(f, T)
    ci = instance(f, T).cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt))
        ci = ci.next
    end
    return ci
end
bits(ci) = (e = CC.decode_effects(ci.ipo_purity_bits); (CC.is_nortsite(e), CC.is_nodyncall(e)))
function rowof(rec, callee)
    rec === nothing && return nothing
    fn = getglobal(P, callee)
    for x in rec.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        x.callee === fn && return x
        any(t -> (mi = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; mi isa Core.MethodInstance && mi.def isa Method && mi.def.name === callee), x.targets) && return x
    end
    # a splat's row: `_apply_iterate`
    for x in rec.rows
        x.flags & CC.CRF_NESTED == 0 || continue
        x.callee === Core._apply_iterate && return x
    end
    return nothing
end
const KINDS = Dict(CC.CR_FACT => "fact", CC.CR_SPLIT => "split", CC.CR_OPERATION => "operation", CC.CR_DECLARED => "declared",
                   CC.CR_CALLABLE => "callable", CC.CR_BUILTIN => "builtin", CC.CR_CONSTANT => "constant",
                   CC.CR_RTSITE => "rtsite", CC.CR_DYNAMIC => "dynamic", CC.CR_NOMETHOD => "nomethod")
function rowstr(r)
    r === nothing && return "none"
    fl = String[]
    r.flags & CC.CRF_COVERING != 0 && push!(fl, "covering")
    r.flags & CC.CRF_AMBIGUOUS != 0 && push!(fl, "ambiguous")
    r.flags & CC.CRF_SPARAMS != 0 && push!(fl, "sparams")
    r.flags & CC.CRF_RAISES != 0 && push!(fl, "raises")
    b = String[]
    r.below & CC.CRB_DYNCALL != 0 && push!(b, "dyn")
    r.below & CC.CRB_RTSITE != 0 && push!(b, "rt")
    return string(KINDS[r.kind], " [", join(fl, ","), "] targets ", length(r.targets), " below [", join(b, ","), "]")
end
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
function optimized(f, T, facts::Bool, callee::Symbol)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(f), T}; optimize = true, interp))
    fn = getglobal(P, callee)
    dyn = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === fn, src.code)
    raises = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === Core.throw_methoderror, src.code)
    inv = count(st -> Meta.isexpr(st, :invoke) && (m = st.args[1]; mi = m isa Core.CodeInstance ? CC.get_ci_mi(m) : m; mi isa Core.MethodInstance && mi.def isa Method && mi.def.name === callee), src.code)
    apply = any(st -> Meta.isexpr(st, :call) && val(st.args[1]) === Core._apply_iterate, src.code)
    return (dyncall = dyn, raises, invoke = inv, apply), src
end
# the call's info as inference leaves it in the code as written (for the predicate)
function settle(f, T, facts::Bool, callee::Symbol)
    HAS || return "-"
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts)
    mi = instance(f, T)
    frame = CC.typeinf_frame(interp, mi, false)
    frame === nothing && return "?"
    out = String[]
    two = hasmethod(CC.lookup_cases_settle, Tuple{Any, CC.AbstractInterpreter})
    for info in frame.stmt_info
        info isa CC.ApplyCallInfo && (info = info.call)
        inner = info isa CC.ConstCallInfo ? info.call : info
        if inner isa CC.MethodMatchInfo || inner isa CC.UnionSplitInfo
            push!(out, string(two ? CC.lookup_cases_settle(info, interp) : CC.lookup_cases_settle(inner)))
        end
    end
    return join(out, ",")
end

const SHOW = Set([:S2ci, :C1, :C2, :C3, :C5])
println("# p1b julia ", Base.GIT_VERSION_INFO.commit_short, " lookup_cases_settle defined: ", HAS)
for (name, callee, T, body) in SHAPES
    ft = getglobal(Main, Symbol("ft_", name)); pl = getglobal(Main, Symbol("pl_", name))
    ci = code(ft, T)
    o, src = optimized(ft, T, true, callee)
    println(rpad(string(name), 4), " facts  bits ", bits(ci), " | row ", rowstr(rowof(CC.call_record(ci), callee)),
            " | code ", o, " | settle ", settle(ft, T, true, callee))
    cip = code(pl, T)
    rec, how = CC.call_record_on_demand(instance(pl, T), Base.get_world_counter(), false)
    op, srcp = optimized(pl, T, false, callee)
    println(rpad(string(name), 4), " plain  bits ", bits(cip), " | row ", rowstr(rowof(rec, callee)), " (", how, ")",
            " | code ", op, " | settle ", settle(pl, T, false, callee))
    if name in SHOW
        println("  optimized code of ", ft, ":")
        for (i, st) in enumerate(src.code)
            println("    ", i, "  ", st)
        end
    end
end

# S11: Base's getproperty at a value typed Any (plain code only: in a module that declares facts a call at Any of Base's
# function is a run-time site by facts)
gx(v::Vector{Any}) = v[1].x
@assert precompile(gx, (Vector{Any},))
let ci = code(gx, Vector{Any})
    rec, how = CC.call_record_on_demand(instance(gx, Vector{Any}), Base.get_world_counter(), false)
    interp = CC.NativeInterpreter(Base.get_world_counter(); facts = false)
    src, _ = only(Base.code_typed_by_type(Tuple{typeof(gx), Vector{Any}}; optimize = true, interp))
    rows = [r for r in rec.rows if r.flags & CC.CRF_NESTED == 0 && (r.callee === getproperty || any(t -> (m = t isa Core.CodeInstance ? CC.get_ci_mi(t) : t; m isa Core.MethodInstance && m.def isa Method && m.def.name === :getproperty), r.targets))]
    println("S11  plain  bits ", bits(ci), " | getproperty rows: ", [rowstr(r) for r in rows], " (", how, ")")
    for (i, st) in enumerate(src.code); println("    ", i, "  ", st); end
end
