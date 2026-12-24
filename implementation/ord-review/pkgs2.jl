# pkgs2.jl: what the images of pkgs/ hold: per code instance its policy, type, whether it is valid after OrL, and the calls and edges its code has.
using OrO: OrO; import OrP, OrF
const D = Any[]
for M in (OrP, OrF, OrO), nm in names(M; all = true); f = getglobal(M, nm); f isa Function || continue; for m in methods(f), mi in Base.specializations(m); m.module === M || continue
    ci = isdefined(mi, :cache) ? mi.cache : nothing; while ci !== nothing; push!(D, (mi, ci)); ci = isdefined(ci, :next) ? ci.next : nothing; end; end; end
short(e) = e isa Core.CodeInstance ? "CI:" * short(e.def) * (e.flags & 0x20 != 0 ? "/F" : "/P") : e isa Core.MethodInstance ? string(e.def.name, "(", join(e.specTypes.parameters[2:end], ","), ")") : e isa Core.Binding ? "" : string(e)
calls(ci) = (s = try ci.inferred isa String || ci.inferred isa Core.CodeInfo ? Base._uncompressed_ir(ci, ci.inferred) : nothing catch; nothing end; s === nothing ? "no source" : join([sprint(show, x) for x in s.code if Meta.isexpr(x, (:call, :invoke)) && !(x.args[1] isa GlobalRef && x.args[1].mod === Core)], "; "))
Core.eval(Main, :(using OrL: OrL))
for (mi, ci) in D; println(ci.max_world == typemax(UInt) ? "live  " : "ended ", ci.flags & 0x20 != 0 ? "F " : "P ", ci.flags & 0x10 != 0 ? "G2 " : "   ", short(mi), " :: ", ci.rettype, "\n    edges ", first(join(filter(!isempty, [short(e) for e in ci.edges]), " | "), 500), "\n    calls ", first(calls(ci), 420)); end
