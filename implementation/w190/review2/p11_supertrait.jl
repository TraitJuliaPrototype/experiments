# Review 2, probe P11: the declared result of a supertrait's operation, as the library reads it for a record
# (`_declared_result`). P10 found 14 of 41 records with none. Here: a member of `Sub <: Sup`; a later method that
# serves `Sup`'s operation at the member with a result outside the declared one. Is it refused (traits §5.10)?
using TraitWorld
function thrown(ex)
    try
        Core.eval(Main, ex); return nothing
    catch e
        while e isa LoadError; e = e.error; end
        return e
    end
end
@trait Sup begin
    supop(s::Sup)::Int
end
@trait Sub <: Sup begin
    subop(s::Sub)::Int
end
struct M end
supop(x) = 1
subop(x) = 2
println("@implement Sub M: ", thrown(:(@implement Sub M)))
for recs in TraitWorld._CHECKED_LISTS, r in recs
    println("  record: ", r.sig, " trait ", r.trait, " declared result now: ", repr(TraitWorld._declared_result(r)))
end
e = thrown(:(subop(::M) = "sub"))
println("subop(::M) = \"sub\" (the trait's own operation):  ", e === nothing ? "ACCEPTED" : "refused: $(typeof(e))")
e = thrown(:(supop(::M) = "sup"))
println("supop(::M) = \"sup\" (the supertrait's operation): ", e === nothing ? "ACCEPTED" : "refused: $(typeof(e))")
println("supop(M()) = ", repr(Base.invokelatest(supop, M())), "   infer: ", Base.infer_return_type(supop, Tuple{M}), "   (declared Int)")

# the control: the same member by a membership in Sup itself
struct M2 end
println("@implement Sup M2: ", thrown(:(@implement Sup M2)))
e = thrown(:(supop(::M2) = "sup"))
println("supop(::M2) = \"sup\" (a member of Sup directly):  ", e === nothing ? "ACCEPTED" : "refused: $(typeof(e))")
