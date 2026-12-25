# ended.jl: the code that memberships end in a session with the five ports loaded: in traits of one's own, and of a new type in the library's traits
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
@trait EX; @trait EP{A}; @trait EC; @trait EF; @implement EF Vector{T} where {T<:EC}
struct E1; x::Int; end; struct E2; x::Float64; end
function ended(s)
    l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); r = try Core.eval(Main, Meta.parse(s)); "" catch e; first(sprint(showerror, e), 80) end; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
    c = unique(x -> objectid(x), filter(x -> x isa Core.CodeInstance || x isa Core.MethodInstance, l)); println(rpad(s, 40), length(c), " ", r); foreach(x -> println("    ", first(string(x), 160)), first(c, 6))
end
for s in ("@implement EX E1", "@implement EP{Int} E1", "@implement EC E1", "@implement EX E2", "@implement EX Int", "@implement EP{Int} Float64", "@implement EC Float64", "@implement EX Vector{T} where {T<:EC}"); ended(s); end
sets = [n for n in names(TraitWorld) if isdefined(TraitWorld, n) && getglobal(TraitWorld, n) isa Type && TraitWorld.istrait(getglobal(TraitWorld, n))]; println("the library's traits: ", length(sets))
tot = 0; for n in sets; l = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); try Core.eval(Main, Meta.parse("@implement $n E1")) catch; end; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); c = length(unique(objectid, filter(x -> x isa Core.CodeInstance || x isa Core.MethodInstance, l))); c > 0 && println("  ", n, " ", c); global tot += c; end
println("a new type in each of them: ended ", tot)
