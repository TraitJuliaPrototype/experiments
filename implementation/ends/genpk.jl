# genpk.jl <dir>: the sweep's cases as packages, one set per route and type E (images.sh):
#   A<k> the types, traits and memberships of each case in a submodule, with callers asked while the image is written (the "no" in A's image);
#   U<k> on A<k>: more callers, asked while its image is written;   L<k> on A<k>: the later definitions.
include("cases.jl"); using UUIDs; const D = ARGS[1]; const CS = allcases()
groups = Dict{String,Vector{Int}}(); order = String[]
for (i, c) in enumerate(CS); g = join(split(c.name, " | ")[1:2], " | "); g = occursin("| -", g) ? "methods" : g; haskey(groups, g) || (groups[g] = Int[]; push!(order, g)); push!(groups[g], i); end
uid(n) = string(uuid5(UUID("7a4c0c5e-0c57-4a86-9a44-5d3c1f7b9e01"), n)); const TW = "9a22e8b8-0000-4000-8000-000000000001"
twuuid = (t = read(joinpath(ENV["LIB"], "Project.toml"), String); match(r"uuid\s*=\s*\"([^\"]+)\"", t)[1])
function pkg(n, deps, src)
    mkpath(joinpath(D, n, "src")); write(joinpath(D, n, "src", "$n.jl"), src)
    write(joinpath(D, n, "Project.toml"), "name = \"$n\"\nuuid = \"$(uid(n))\"\nversion = \"0.1.0\"\n\n[deps]\nTraitWorld = \"$twuuid\"\n" * join(["$d = \"$(uid(d))\"\n" for d in deps]))
end
# the names a case's module defines, for the modules that take them from A
function names_(c)
    ns = ["AD", "D", "M", "N"]
    for s in c.pre, m in eachmatch(r"(?:@trait|struct|type|function|const)\s+(\w+)|(?:^|; |@noinline )(g|t|h|seth|setg)\(", s); push!(ns, something(m[1], m[2])); end
    unique(ns)
end
asks = "\n" * join(["$s" for (_, s) in OLDASKS], "; ") * "\n"
open(joinpath(D, "groups.txt"), "w") do io
    for (k, g) in enumerate(order)
        ids = groups[g]; println(io, k, "|", g, "|", join(ids, " "))
        head = "using TraitWorld\n"
        pkg("EA$k", String[], "module EA$k\n" * join(["module C$i\n$head$TYPES\n$(join(CS[i].pre, "\n"))\nconst BODY = $(repr(CS[i].body))\n$(callers(CS[i]))$(asks)end\n" for i in ids]) * "end\n")
        imp(i) = "import EA$k.C$i: $(join(names_(CS[i]), ", "))\n"
        pkg("EU$k", ["EA$k"], "module EU$k\nusing EA$k\n" * join(["module C$i\n$head$(imp(i))const BODY = $(repr(CS[i].body))\n$(callers(CS[i]))$(asks)end\n" for i in ids]) * "end\n")
        pkg("EL$k", ["EA$k"], "module EL$k\nusing EA$k\n" * join(["module C$i\n$head$(imp(i))$(CS[i].def)\nend\n" for i in ids]) * "end\n")
    end
end
write(joinpath(D, "imports.txt"), join([join(names_(c), ", ") for c in CS], "\n") * "\n")
