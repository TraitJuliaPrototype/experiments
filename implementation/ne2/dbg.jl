# a row's entries through the bounds check, with the record of each call (debugging): the package defined as the
# corpus defines it (the switch on, `@enforce_fully_typed` kept); each method of the module listed
using TraitWorld
TraitWorld.Bounds.bounds_engine!(true)
r = Base.include(Module(), ARGS[1])
inner(e) = (while e isa LoadError; e = e.error; end; e)
function show_rep(rep)
    for v in rep.verdicts
        println(v.method.name, " at ", v.sig, ": ", v.verdict, ", returns ", v.rt)
        for c in v.record; println("   row ", c.pc, " ", c.kind, " ", c.sig); end
        for f in v.faults
            println("   fault ", f.kind, ": ", f.what)
            # the methods Julia's lookup finds at a refused call's type, with what the engine reads of each
            for x in f.what.parts
                x isa Type && x <: Tuple || continue
                ms = Base._methods_by_ftype(x, 8, Base.get_world_counter())
                ms isa Vector || continue
                for mm in ms
                    println("      method ", mm.method.sig, " (", mm.method.module, ") forwarder=", TraitWorld._is_forwarder(mm.method), " covers=", mm.fully_covers)
                end
            end
        end
        for f in v.residuals; println("   residual ", f.kind, ": ", f.what); end
    end
end
err = try include_string(Main, r.package); nothing catch e; inner(e) end
println("the package: ", err === nothing ? "defines" : first(sprint(showerror, err), 400))
err isa TraitWorld.BoundsCheckError && show_rep(err.report)
if err === nothing
    for m in eachmatch(r"module (\w+)\n(.*?)\nend\n"s, r.package)
        occursin("@enforce_fully_typed", m.captures[2]) || continue
        M = getglobal(Main, Symbol(m.captures[1]))
        for f in names(M; all = true)
            x = getglobal(M, f)
            x isa Function || x isa Type || continue
            for mm in methods(x)
                mm.module === M && println("method ", mm.sig, " forwarder=", TraitWorld._is_forwarder(mm))
            end
        end
        println("entries: ", TraitWorld.package_entries(M))
        show_rep(Base.invokelatest(check_bounds, M))
    end
end
