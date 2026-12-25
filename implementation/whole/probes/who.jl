# who asks the closed check in the target session: the run-time mode's hook, with its time, its site and the call's stack.
#     run in a directory with the session's files; the session up to its builds, or only `using` and what QUICK names
using TraitWorld
const TW = TraitWorld; const HOOK = TW._fully_typed_hook; const NHOOK = Ref(0); const SEEN = IdDict{Any,Int}()
function hook(site)
    n = get(SEEN, site[1], 0); SEEN[site[1]] = n + 1
    n == 0 || return HOOK(site)
    t = time(); st = stacktrace(); NHOOK[] += 1
    try HOOK(site) finally
        println("HOOK\t", round(time() - t, digits = 3), " s\t", site[1], "\tmodule ", site[1].def.module, "\tmode ", ccall(:jl_get_module_trait_options, Cint, (Any,), site[1].def.module))
        for f in st[2:min(end, 9)]; println("    ", f.func, " @ ", basename(string(f.file)), ":", f.line); end
    end
    return nothing
end
ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), hook)
src = read(joinpath(@__DIR__, "session.jl"), String); src = first(split(src, "#-- 7 a quick binary"))
for part in split(src, r"^#-- "m; keepempty = false)
    name, body = split(part, '\n'; limit = 2); t = time(); n = NHOOK[]
    r = include_string(Main, String(body)); Base.invokelatest(show, IOContext(devnull, :limit => true), MIME"text/plain"(), r)
    println("INPUT\t", name, "\t", round(time() - t, digits = 3), " s\thooks ", NHOOK[] - n); flush(stdout)
end
