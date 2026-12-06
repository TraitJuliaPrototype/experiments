# Review 2, probe P6: with the library as it is. The events that change which method serves a checked call
# (the dispatch to the serving method itself, not a call below its body), and what Julia does to the serving
# method's kept instance: (c) the serving method deleted, a wider method takes the call; (m) a later membership
# makes a method at another trait take the call; (a) a more specific method (today's refusal, the control).
using TraitWorld
function thrown(ex)
    try
        Core.eval(Main, ex); return nothing
    catch e
        while e isa LoadError; e = e.error; end
        return e
    end
end
function chain(label, f, tt, m = nothing)
    m === nothing && (m = which(f, tt))
    mi = Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec())
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    n = 0
    while ci isa Core.CodeInstance
        n += 1
        println("  ", label, ": ", m.sig, " CI#", n, " flags=0x", string(ci.flags, base = 16), " worlds=", Int(ci.min_world), ":",
                ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)), " rettype=", ci.rettype)
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
    n == 0 && println("  ", label, ": ", m.sig, " no instance")
end
latest(f, args...) = Base.invokelatest(f, args...)

# (c) deletion of the serving method
@trait SzC begin
    szc(s::SzC)::Int
end
struct Sc end
szc(x) = "any"
szc(s::Sc) = 1
println("c: @implement: ", thrown(:(@implement SzC Sc)))
mc = which(szc, Tuple{Sc})
Base.infer_return_type(szc, Tuple{Sc})
chain("c before", szc, Tuple{Sc}, mc)
println("c: delete_method(szc(::Sc)): ", thrown(:(Base.delete_method($mc))))
chain("c after the deletion", szc, Tuple{Sc}, mc)
println("c: szc(Sc()) now = ", repr(latest(szc, Sc())), "   infer: ", Base.infer_return_type(szc, Tuple{Sc}), "   (declared Int)")

# (m) a later membership: a method of the operation at another trait
@trait SzM begin
    szm(s::SzM)::Int
end
@trait Lab begin
    labname(s::Lab)::String
end
struct Sm end
szm(x) = 1
szm(x::Lab) = "lab"
labname(::Sm) = "sm"
println("m: @implement SzM Sm: ", thrown(:(@implement SzM Sm)))
mm = which(szm, Tuple{Sm})
Base.infer_return_type(szm, Tuple{Sm})
chain("m before", szm, Tuple{Sm}, mm)
println("m: @implement Lab Sm: ", thrown(:(@implement Lab Sm)))
chain("m after the membership (the method that served before)", szm, Tuple{Sm}, mm)
println("m: szm(Sm()) now = ", repr(latest(szm, Sm())), "   infer: ", Base.infer_return_type(szm, Tuple{Sm}), "   (declared Int)")

# (a) control: a more specific method of the operation: refused today, before it exists
@trait SzA begin
    sza(s::SzA)::Int
end
struct Sa end
sza(x) = 1
println("a: @implement: ", thrown(:(@implement SzA Sa)))
e = thrown(:(sza(::Sa) = "one"))
println("a: sza(::Sa) = \"one\": ", e === nothing ? "ACCEPTED" : "refused: $(typeof(e))")
