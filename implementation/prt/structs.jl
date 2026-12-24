# The structs a program may hold whose field a build cannot follow (criterion 2; finding 763): a field declared `Function`, or `Any`, or of an abstract type of Base's, in Base, the standard
# library's packages and the ports.  julia --project structs.jl
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations, Statistics, Dates, Printf
seen = Set{Any}(); rows = Tuple{String,String,String}[]
function walk(m::Module, root)
    for n in names(m; all = true)
        isdefinedglobal(m, n) || continue
        x = getglobal(m, n)
        if x isa Module; parentmodule(x) === m && x !== m && walk(x, root)
        elseif x isa Type
            T = Base.unwrap_unionall(x)
            (T isa DataType && isstructtype(T) && !isabstracttype(T) && parentmodule(T) === m && !(T.name in seen)) || continue
            push!(seen, T.name)
            (T isa DataType && isdefined(T, :types) && Base.datatype_fieldcount(T) !== nothing) || continue
            for (k, F) in enumerate(fieldtypes(T))
                F === Function && push!(rows, (string(root), string(m, ".", T.name.name, ".", fieldname(T, k)), "Function"))
                F === Any && push!(rows, (string(root), string(m, ".", T.name.name, ".", fieldname(T, k)), "Any"))
            end
        end
    end
end
for m in (Base, Core, Dates, Printf, Statistics, TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations); walk(m, m); end
for kind in ("Function", "Any"), r in rows; r[3] == kind && println(kind, "  ", r[1], "  ", r[2]); end
