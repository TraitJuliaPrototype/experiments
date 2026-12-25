# trace230.jl: where the two codes of x2(Int, Int) come from: each end of its inference, with the frames above it
src = read(joinpath(@__DIR__, "order230.jl"), String); include_string(Main, src[1:findfirst("for i in 1:6", src)[1]-1])
if get(ENV, "SHOW", "") == "1"
Core.eval(CC, quote
    const RV_LOG = Any[]
    rv_up(f) = (out = Any[]; while f !== nothing; mi = frame_instance(f); mi isa MethodInstance && push!(out, (mi, f isa InferenceState ? is_cached(f) : :ir)); f = frame_parent(f); length(out) > 30 && break; end; out)
end)
let src = read(joinpath(Sys.BINDIR, "..", "..", "Compiler", "src", "typeinfer.jl"), String)
    o = findfirst("\nfunction finishinfer!(me::InferenceState", src)[1]; b = findnext("\nend\n", src, o)[end]; t = src[o:b]; k = findfirst(r"\)\n", t)[end]
    Core.eval(CC, Meta.parse(string(t[1:k], "    push!(RV_LOG, (me.linfo, me.bestguess, is_cached(me), me.cycleid, me.frameid, rv_up(me)))\n", t[k+1:end])))
end
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
# ARGS: the questions in their order, by the function entered at; "-2" asks with nothing kept before or after it (as `none`), "2" asks and keeps
else; Core.eval(CC, :(const RV_LOG = Any[])); end
const OWN = IdDict{Any,Int}()
codes(at) = for (n, f) in ((:x2, x2), (:x3, x3), (:x4, x4), (:x7, x7), (:x9, x9)), me in methods(f), mi in Base.specializations(me)
    ci = isdefined(mi, :cache) ? mi.cache : nothing; out = String[]
    while ci !== nothing
        o = ci.owner === nothing ? "julia" : ci.owner === TW._BUILD_BASE ? "KEPT" : string("check", get!(OWN, ci.owner, length(OWN) + 1))
        ci.owner === nothing || push!(out, string(o, ci.max_world == typemax(UInt) ? "" : "(ended)", " ", ci.rettype)); ci = isdefined(ci, :next) ? ci.next : nothing
    end
    println("      ", at, " ", n, Tuple(mi.specTypes.parameters[2:end]), ": ", join(out, " | "))
end
TW._drop_kept_checks!()
for a in ARGS
    get(ENV, "CODES", "") == "1" && a != first(ARGS) && Base.invokelatest(codes, "before " * a)
    a == "x" && (TW._drop_kept_checks!(); println("== x"); continue)
    e = Dict("1"=>e1, "2"=>e2, "3"=>e3, "4"=>e4, "7"=>e5, "9"=>e6)[lstrip(a, '-')]
    empty!(CC.RV_LOG); println("== ", a, ": ", startswith(a, "-") ? none(e) : says(e)); ns = (:x1, :x2, :x3, :x4, :x7, :x9)
    get(ENV, "SHOW", "") == "1" || continue
    for (mi, rt, cached, cyc, id, up) in CC.RV_LOG
        mi.def.name in ns || continue
        println("  ", mi.def.name, Tuple(mi.specTypes.parameters[2:end]), " => ", rt, cached ? "" : " at constants", " cycle ", cyc, " frame ", id, "   under ", join([string(m.def.name, c === true ? "" : "'") for (m, c) in up[2:end] if m.def isa Method && m.def.name in ns], " < "))
    end
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
