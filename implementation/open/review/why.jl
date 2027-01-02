# why.jl <file> <number>: what the check's record says of f in one program
using TraitWorld
src = read(joinpath(@__DIR__, "cases.jl"), String); src = replace(src, "main(ARGS[1]" => "false && main(ARGS[1]"); include_string(Main, src, joinpath(@__DIR__, "cases.jl"))
const file, n = ARGS[1], parse(Int, ARGS[2])
t = split(read(file, String), r"^## "m)[2:end][n]; ls = split(t, '\n')
println("## ", ls[1]); body = join([l for l in ls[2:end] if !startswith(l, "#> ") && !startswith(l, "#+ ")], '\n')
PK, no = load("P", "@trait_module bounded = false", body); PK === nothing && error(no)
r = check_fully_typed(PK)
for v in r.check.verdicts
    v.method.name === :f || continue
    println(v.verdict, "  ", v.sig, " -> ", v.rt); foreach(x -> println("   fault ", x.kind, " ", x.what), v.faults)
    for x in v.record; println("   row ", x.kind, " ", x.sig); end
end
