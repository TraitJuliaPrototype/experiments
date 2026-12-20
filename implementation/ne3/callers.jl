# ne3: the callers of the instances a core's check compiles per type (`setindex!` of a `Dict{Any,Nothing}` and `get!` at a
# key of type `Type{X}`, the compile trace's most frequent): after the check, each such instance's backedges.
#     julia --project=<env> callers.jl <package> <module>
pkg, modname = ARGS
using TraitWorld
@eval using $(Symbol(pkg))
M = getfield(getfield(Main, Symbol(pkg)), Symbol(modname))
TraitWorld._BUILD_BASE_STATE.read = true          # as in a precompile process: no build's Base
TraitWorld.Bounds.check_bounds(M)
callers = Dict{String,Int}()
n = 0
for f in (setindex!, get!, push!, in, haskey)
    for m in methods(f)
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance || continue
            ps = Base.unwrap_unionall(mi.specTypes).parameters
            any(p -> p isa DataType && p <: Type && p !== Type && !(p isa UnionAll) && p.name === Type.body.name, ps) || continue
            global n += 1
            isdefined(mi, :backedges) || continue
            for b in mi.backedges
                c = b isa Core.CodeInstance ? b.def : b
                c isa Core.MethodInstance || continue
                k = string(nameof(f), " <- ", c.def isa Method ? string(c.def.module, ".", c.def.name, " (", basename(string(c.def.file)), ":", c.def.line, ")") : string(c))
                callers[k] = get(callers, k, 0) + 1
            end
        end
    end
end
println("callers.jl ", modname, ": instances at a type value's own type: ", n)
for (k, v) in sort(collect(callers); by = x -> -x[2])[1:min(30, end)]
    println("  ", lpad(v, 5), "  ", k)
end

# the first caller outside Base of each `setindex!(::Dict{Any,Nothing}, ::Nothing, ::Type{X})`, by a walk up the backedges
up(mi) = Any[(b isa Core.CodeInstance ? b.def : b) for b in (isdefined(mi, :backedges) ? mi.backedges : Any[]) if (b isa Core.CodeInstance ? b.def : b) isa Core.MethodInstance]
first_outside = Dict{String,Int}(); k = 0
for m in methods(setindex!), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    ps = Base.unwrap_unionall(mi.specTypes).parameters
    (length(ps) == 4 && ps[2] === Dict{Any,Nothing} && ps[4] isa DataType && ps[4].name === Type.body.name) || continue
    global k += 1
    seen = IdSet{Any}(); work = Any[(mi, 0)]
    while !isempty(work)
        x, d = popfirst!(work)
        x in seen && continue; push!(seen, x)
        mod = x.def isa Method ? x.def.module : nothing
        if mod !== Base && d > 0
            key = string(x.def.module, ".", x.def.name, " (", basename(string(x.def.file)), ":", x.def.line, ") at ", first(string(x.specTypes), 120))
            first_outside[key] = get(first_outside, key, 0) + 1
            continue
        end
        d < 8 && append!(work, [(y, d + 1) for y in up(x)])
    end
end
println("setindex!(::Dict{Any,Nothing}, ::Nothing, ::Type{X}) instances: ", k, "; first callers outside Base:")
for (kk, v) in sort(collect(first_outside); by = x -> -x[2])[1:min(15, end)]
    println("  ", lpad(v, 5), "  ", kk)
end
