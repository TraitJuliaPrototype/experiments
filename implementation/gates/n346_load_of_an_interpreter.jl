# n346 (finding 1044; compiler §3.2): a package with an interpreter of its own ends next to none of the compiler's code. The compiler calls through frames and queues whose interpreter has no
# known type; inference does not follow such a call (`Compiler.at_interp`), so no second compiler for `::AbstractInterpreter` is in the image. REPL, which every interactive session loads, is
# such a package; the second is written here, and works.
bad = 0; ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || (global bad += 1); c)
const Cm = Base.Compiler
inside(m) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
function pieces()
    r = Core.CodeInstance[]
    Base.visit(Core.methodtable) do m; m isa Method && inside(m.module) || return
        for mi in Base.specializations(m); mi isa Core.MethodInstance && isdefined(mi, :cache) || continue; c = mi.cache
            while true; c.owner === nothing && c.max_world == typemax(UInt) && push!(r, c); isdefined(c, :next) || break; c = c.next; end; end; end
    r
end
before = pieces(); Base.require(Base.PkgId(Base.UUID("3fa0cd96-eef1-5676-8a61-b3b8758bbffb"), "REPL"))
n = count(c -> c.max_world != typemax(UInt), before); ok(length(before) > 1000 && n <= 100, "REPL's load ends $n of $(length(before)) pieces of the compiler's code, right: at most 100")
struct Own <: Cm.AbstractInterpreter; world::UInt; cache::Vector{Cm.InferenceResult}; seen::Vector{Any}; code::IdDict{Core.CodeInstance,Core.CodeInfo}; end
Own() = Own(Base.get_world_counter(), Cm.InferenceResult[], Any[], IdDict{Core.CodeInstance,Core.CodeInfo}())
Cm.InferenceParams(::Own) = Cm.InferenceParams(); Cm.OptimizationParams(::Own) = Cm.OptimizationParams(); Cm.get_inference_world(i::Own) = i.world
Cm.get_inference_cache(i::Own) = i.cache; Cm.cache_owner(::Own) = :own346; Cm.codegen_cache(i::Own) = i.code
Cm.abstract_call_gf_by_type(i::Own, @nospecialize(f), a::Cm.ArgInfo, si::Cm.StmtInfo, @nospecialize(t), sv::Cm.AbsIntState, n::Int) = (push!(i.seen, f); invoke(Cm.abstract_call_gf_by_type, Tuple{Cm.AbstractInterpreter,Any,Cm.ArgInfo,Cm.StmtInfo,Any,Cm.AbsIntState,Int}, i, f, a, si, t, sv, n))
# (what a package's image takes of the compiler: inference follows from `typeinf` at the package's interpreter, as REPL's precompilation relies on)
Base.code_typed(Cm.typeinf, (Own, Cm.InferenceState))
at_own(f) = any(m -> any(mi -> mi isa Core.MethodInstance && isdefined(mi, :cache) && mi.specTypes <: Tuple{Any,Own,Vararg}, Base.specializations(m)), methods(f))
missing_ = filter(n -> !at_own(getglobal(Cm, n)), [:doworkloop, :typeinf_local, :finish_nocycle, :finish_cycle, :optimize, :finish!, :abstract_call, :abstract_call_method])
ok(isempty(missing_), "inference of `typeinf` at the package's interpreter reaches the compiler it runs; not reached: $(isempty(missing_) ? "nothing" : join(missing_, ", "))")
even(n) = n == 0 ? true : odd(n - 1); odd(n) = n == 0 ? false : even(n - 1); f346(v) = even(length(v)) ? sum(v) : zero(eltype(v))
own = Own(); r = only(Base.code_typed(f346, (Vector{Float64},); interp = own))
ok(r[2] === Float64 && sum in own.seen && odd in own.seen, "an interpreter of a package's own, over a call and a cycle: $(r[2]), its method was asked $(length(own.seen)) times")
bad == 0 ? println("PASS") : (println("FAIL: $bad"); exit(1))
