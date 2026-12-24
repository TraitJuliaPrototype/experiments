# what the runtime's own inference gives, read from the code instance it kept (not `return_types`, whose inference is plain)
function kept(f, T::Tuple)
    s = Tuple{Core.Typeof(f), T...}; precompile(s)
    mi = Base.method_instance(f, T); ci = mi !== nothing && isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        ci.owner === nothing && ci.max_world == typemax(UInt) && return ci
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    return nothing
end
rt(f, T::Tuple) = (ci = kept(f, T); ci === nothing ? "none kept" : ci.rettype)
narrow(@nospecialize t) = t isa Type && (isconcretetype(t) || t isa Union && all(isconcretetype, Base.uniontypes(t)))
byfacts!(m) = isdefined(Core, :implements) && Core.eval(m, :(Base.Experimental.@compiler_options facts=true))
