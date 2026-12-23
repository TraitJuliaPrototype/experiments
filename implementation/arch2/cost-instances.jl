# The instances a demonstrator's program uses of a package's methods (as instances.jl does for a port's tests).   SETTING=off
#     julia cost-instances.jl <cost/app-….jl> <module, as Main.X or a loaded package's name> <out>
using TraitWorld
app, name, out = ARGS
include(app)
Base.invokelatest(App.tmain, String.(split(get(ENV, "APPARGS", ""))))
const FOUND = unique(m for m in values(Base.loaded_modules) if nameof(m) === Symbol(name))
M = isempty(FOUND) ? nothing : only(FOUND)
if M === nothing      # a submodule of a loaded package
    M = first(getglobal(m, Symbol(name)) for m in values(Base.loaded_modules) if isdefined(m, Symbol(name)) && getglobal(m, Symbol(name)) isa Module)
end
for m in values(Base.loaded_modules); isdefined(Main, nameof(m)) || Core.eval(Main, :(const $(nameof(m)) = $m)); end
ALLM = Method[]
inside(x) = (while x !== parentmodule(x); x === M && return true; x = parentmodule(x); end; x === M)
Base.visit(m -> (m isa Method && inside(m.module) && push!(ALLM, m); nothing), Core.methodtable)
global n = 0; global lost = 0
open(out, "w") do io
    for m in sort!(ALLM; by = m -> (string(m.file), m.line)), mi in Base.specializations(m)
        s = mi.specTypes
        (s isa DataType && Base.isdispatchtuple(s) && !startswith(string(m.name), "#")) || continue
        t = repr(s); ok = try Core.eval(Main, Meta.parse(t)) === s catch; false end
        ok ? (println(io, t); global n += 1) : (global lost += 1)
    end
end
println(name, ": ", n, " instances of ", length(ALLM), " methods; ", lost, " that cannot be written down")
