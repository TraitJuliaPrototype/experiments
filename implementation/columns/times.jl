# One module's check, each entry read as shipped, or with its variables open where rule S* leaves them open.   times.jl <port|comp> <module> <shipped|open> <count.sh's dir>
using TraitWorld
const B = TraitWorld.Bounds; const KIND, NAME, MODE, D = ARGS
if KIND == "port"
    @eval using TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
    const M = NAME == "TableCore" ? TraitTables.TableCore : NAME == "CSVCore" ? TraitCSV.CSVCore : NAME in ("PlotCore", "Backend") ? getglobal(TraitMakie, Symbol(NAME)) : only(m for m in Base.loaded_modules_array() if nameof(m) === Symbol(NAME))
else
    const M = Base.require(Main, Symbol(NAME))
end
const OPEN = Set{Tuple{String,String}}()          # (file:line, variable) that S* leaves open
for l in eachline(joinpath(D, "$KIND-$NAME.tsv")); p = split(l, '\t'); p[1] == "V" && p[12] == "open" && push!(OPEN, (p[3], p[6])); end
function run(M)
    n = o = p = 0; t0 = time(); U = B.UnionCheck()
    for m in B.bounds_entries(M)
        at = string(basename(string(m.file)), ":", m.line); open = m.sig isa UnionAll ? Symbol[x.first for x in B.union_vars(U, m) if (at, string(x.first)) in OPEN] : Symbol[]
        n += 1
        for cs in (MODE == "open" && !isempty(open) ? B.check_signatures_of(m; open) : B.check_signatures_of(m))
            cs.sig === nothing && continue
            B.TWO[] = MODE == "open" && !isempty(open)
            r = try B.check_bounds(M; ms = Method[m], at = cs, builds = false) finally B.TWO[] = false end
            p += all(v -> v.verdict === :pass, r.verdicts)
        end
        o += !isempty(open)
    end
    return n, o, p, round(time() - t0, digits = 2)
end
println(join(("TIME", NAME, MODE, Base.invokelatest(run, M)...), '\t'))
