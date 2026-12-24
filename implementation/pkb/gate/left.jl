# left.jl load|build : what a check leaves. `load`: in a session, the package FTP2 loaded from its image. `build`: in a process that writes an object (a
# trimmed build's), the program's two modules evaluated as a build's script evaluates them; it exits before the object is written.
if ccall(:jl_generating_output, Cint, ()) != 0
    Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project()
end
using TraitWorld, FTP2
const TW = TraitWorld; const CC = Core.Compiler
function left()   # the closed checks' code in Julia's caches
    owned = 0
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            (mi isa Core.MethodInstance && isdefined(mi, :cache)) || continue
            ci = mi.cache
            while ci isa Core.CodeInstance
                ci.owner isa CC.ClosedCheck && (owned += 1); ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return owned
end
# the compiled code of the check at a module's end
function check_code()
    for mi in Base.specializations(only(methods(TW._package_check_at_end)))
        mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
        ci = mi.cache
        while ci isa Core.CodeInstance
            ci.owner === nothing && ci.max_world == typemax(UInt) && ci.invoke != C_NULL && return ci
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    return nothing
end
# the library's compiled code whose world has ended (none is at a stand-in: `drop!` takes those out of the caches)
function ended()
    n = 0; names = Set{Symbol}()
    Base.visit(Core.methodtable) do m
        m isa Method && (m.module === TW || parentmodule(m.module) === TW) || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while ci isa Core.CodeInstance
                ci.owner === nothing && ci.max_world != typemax(UInt) && !CC.has_standin(mi.specTypes) && (n += 1; push!(names, m.name))
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return n, names
end
const KIND = ENV["LEFT_KIND"]
if KIND == "load"
    println("load: the checks' code instances in the image: ", left())
else
    P = split(read(joinpath(@__DIR__, "prog2.jl"), String), r"(?=\n# the program's block)")
    Core.eval(Main, :(using TraitWorld, FTP2))
    include_string(Main, String(P[2])); c1 = check_code()
    include_string(Main, String(P[3])); c2 = check_code()
    let (n, names) = ended()
        println("build: the library's compiled code ended: ", n, " ", sort!(collect(names)))
        println("build: the check's among it: ", count(in(names), (:_check_methods, :_walk_and_narrow!, :_judge_results, :_package_check_at_end, :call_rule)))
    end
    println("build: the checks' code instances left: ", left(), "; the check's own code ", c1 === nothing ? "ended at the first" : c1 === c2 ? "held" : "compiled again")
end
flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
