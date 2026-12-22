# w352b (E-748): code ended in every world while inference holds it, each site by itself, no threads and no library. The
# ending is the runtime's own (jl_invalidate_code_instance at the code's first world less one: what a failed check does).
#   cached   a cached callee's answer (return_cached_result)        rule: taken, and the caller is ended when it finishes
#   irint    the callee's typed code run by the constant interpreter rule: no interpretation, no error
#   edgeci   the code made to stand for a constant's call (codeinst_as_edge) whose callee was ended: rule: it is ended too
#   unfilled an instance not filled yet (its worlds are 1:0)        rule: still an error
const CC = Core.Compiler
@noinline c0(x) = x + 1
c1(x) = x + 1    # (its source is kept, which the constant interpreter needs)
f0(x) = c0(x) * 2
mi_of(f, T) = CC.specialize_method(which(f, T), Tuple{typeof(f), T.parameters...}, Core.svec())
ci_of(f, T) = (precompile(f, Tuple(T.parameters)); mi_of(f, T).cache)
ended(ci) = ci.max_world < ci.min_world
interp = CC.NativeInterpreter(Base.get_world_counter())
frame() = CC.InferenceState(CC.InferenceResult(mi_of(f0, Tuple{Int})), :no, interp)
try_(f) = try f() catch e; "raised " * first(sprint(showerror, e), 60) end
c = ci_of(c0, Tuple{Int})
sv = frame()
ccall(:jl_invalidate_code_instance, Cvoid, (Any, UInt), c, c.min_world - 1)
println("endedge: ended: ", ended(c), " (", Int(c.min_world), ":", Int(c.max_world), ")")
r = try_(() -> (CC.return_cached_result(interp, which(c0, Tuple{Int}), c, sv, false, false); "taken, frame's worlds hold its world: $(sv.world.this in sv.world.valid_worlds)"))
println("endedge: cached: ", r)
d = ci_of(c1, Tuple{Int}); d0 = CC.IRInterpretationState(interp, d, d.def, Any[CC.Const(c1), CC.Const(1)], CC.get_inference_world(interp))
ccall(:jl_invalidate_code_instance, Cvoid, (Any, UInt), d, d.min_world - 1)
r = try_(() -> (x = CC.IRInterpretationState(interp, d, d.def, Any[CC.Const(c1), CC.Const(1)], CC.get_inference_world(interp)); x === nothing ? "no interpretation" : "interpreted") * (d0 === nothing ? " (before the ending too: tests nothing)" : ""))
println("endedge: irint: ", r)
sv = frame(); push!(sv.edges, c)
r = try_(() -> (e = CC.codeinst_as_edge(interp, sv, nothing); ended(e) ? "ended" : "NOT ended ($(Int(e.min_world)):$(e.max_world == typemax(UInt) ? "max" : Int(e.max_world))) with an ended callee among its edges"))
println("endedge: edgeci: ", r)
u = ccall(:jl_new_codeinst_uninit, Any, (Any, Any), mi_of(c0, Tuple{Int}), nothing)
r = try_(() -> applicable(CC.update_valid_age!, sv, u) ? (CC.update_valid_age!(sv, u); "NO error") : (CC.update_valid_age!(sv, CC.world_range(u)); "NO error"))
println("endedge: unfilled: ", r)
