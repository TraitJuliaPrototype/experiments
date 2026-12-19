# Gate (compiler §10.1, the library's module; §7.6; open issue 312): every hook the library installs is installed in a
# process that writes an output that is not incremental, however it loads the library, as in a session. The hooks are
# read from the library's `__init__` (each `ccall(:jl_set_<name>_hook` and `jl_set_check_endings`, from the file, never
# pinned here) and from the runtime (`jl_library_hooks`). `../w197/prog/hookstate.jl`, ended after its top level
# (HOOKSTATE_EXIT=1), in four processes:
# - a session (the reference);
# - a trimmed build's process (`--trim=safe`, the tree's `juliac-buildscript.jl`), the library from its image (written
#   first; the process must load it from there);
# - the same with `--compiled-modules=no`: the library from its source;
# - a process that writes a system image (`--output-o`, `--output-incremental=no`, no trim).
# In each: the library's `__init__` ran, every hook of `__init__` and every hook and setting the session has is
# installed, the library's records are made up to the memberships images activated, the member used at the top level
# holds the session's answer, and the library's load callbacks and error hints are installed once each, as in the session.
#     julia --project=<TraitWorld> n124_build_has_library_hooks.jl
# project: TraitWorld
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const SYS = normpath(joinpath(Sys.BINDIR, "..", "lib", "julia", "sys.so"))
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w197", "prog", "hookstate.jl")
include(joinpath(IMPL, "w194", "guard.jl"))
const PROJ = dirname(Base.active_project())
fails = String[]

# the hooks the library's `__init__` installs, read from its source
src = Base.find_package("TraitWorld")
text = read(src, String)
m = match(r"\nfunction __init__\(\)\n(.*?)\nend\n"s, text)
m === nothing && error("n124_build_has_library_hooks: no `function __init__()` in $src")
body = m.captures[1]
want = String[]
for c in eachmatch(r"ccall\(:jl_set_(\w+?)_hook\b", body); push!(want, c.captures[1]); end
occursin("ccall(:jl_set_check_endings", body) && push!(want, "check_endings")
unseen = [c.match for c in eachmatch(r"ccall\(:jl_set_\w+", body)
          if !any(w -> c.match == "ccall(:jl_set_$(w)_hook" || (w == "check_endings" && c.match == "ccall(:jl_set_check_endings"), want)]
isempty(unseen) || push!(fails, "the library's __init__ sets what the gate cannot read back: $(join(unseen, ", "))")
println("the library's __init__ (", src, ") installs: ", join(want, " "))

dir = mktempdir()
env = copy(ENV)
env["JULIA_DEPOT_PATH"] = joinpath(dir, "depot") * ":" * join(DEPOT_PATH, ":")
env["JULIA_PKG_OFFLINE"] = "true"
env["HOOKSTATE_EXIT"] = "1"
pc = run(setenv(ignorestatus(`$J -t 1 -J $SYS --startup-file=no --project=$PROJ
                              -e 'Base.Precompilation.precompilepkgs(["TraitWorld"])'`), env))
pc.exitcode == 0 || push!(fails, "the library's image was not written (exit $(pc.exitcode))")
base = `$J -t 1 -J $SYS --startup-file=no --history-file=no --project=$PROJ`
build = `--output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $PROG --output-exe true`
ways = [("session", `$base $PROG`),
        ("image", `$base --output-o $(joinpath(dir, "i.a")) $build`),
        ("source", `$base --compiled-modules=no --output-o $(joinpath(dir, "s.a")) $build`),
        ("sysimage", `$base --output-o $(joinpath(dir, "y.o")) --output-incremental=no
                      -e 'Sys.__init__(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); include(ARGS[1])' $PROG`)]
state = Dict{String,Dict{String,String}}()
for (w, cmd) in ways
    status, peak, dt, out = guarded(setenv(cmd, env); rss_mb = 6000, seconds = 300)
    d = Dict{String,String}()
    for l in split(out, '\n')
        startswith(l, "hookstate: ") || continue
        k, v = split(l[12:end], ": "; limit = 2)
        d[k] = v
    end
    state[w] = d
    println(rpad(w, 9), status, ", ", round(dt, digits = 1), " s: loaded from ", get(d, "loaded from", "?"),
            "; __init__ ran ", get(d, "__init__ ran", "?"), "; ", get(d, "hooks", "no hooks line"))
    status === :ok || push!(fails, "$w: $status after $(round(dt, digits = 1)) s; $(first(out, 300))")
end
hooks(d) = Dict{String,String}(String(a) => String(b) for (a, b) in
                                (split(kv, "=") for kv in split(get(d, "hooks", ""), ' ') if occursin('=', kv)))
s = state["session"]; sh = hooks(s)
for w in want
    get(sh, w, "none") in ("installed", "true") || push!(fails, "session: `$w` is not installed (the gate's reading of the runtime)")
end
for w in ("image", "source", "sysimage")
    d = get(state, w, Dict{String,String}()); h = hooks(d)
    isempty(d) && continue
    w == "image" && !endswith(get(d, "loaded from", ""), ".ji") &&
        push!(fails, "image: the library did not load from its image ($(get(d, "loaded from", "?"))): the way tests nothing")
    w == "source" && get(d, "loaded from", "") != "source" && push!(fails, "source: the library did not load from its source")
    get(d, "__init__ ran", "") == "true" || push!(fails, "$w: the library's __init__ did not run")
    for k in want
        get(h, k, "none") in ("installed", "true") || push!(fails, "$w: `$k` is not installed")
    end
    for (k, v) in sh
        get(h, k, "missing") == v || push!(fails, "$w: `$k` is $(get(h, k, "missing")), the session's $v")
    end
    local mc = match(r"cursor (\d+) of (\d+)", get(d, "records", ""))
    (mc !== nothing && mc.captures[1] == mc.captures[2]) ||
        push!(fails, "$w: the library's records are not made up to the activated memberships ($(get(d, "records", "?")))")
    for k in ("answers at Shape", "package callbacks of the library", "error hints of the library", "twice(Sq(2)) at the top level")
        get(d, k, "?") == get(s, k, "!") || push!(fails, "$w: $k: $(get(d, k, "?")), the session's $(get(s, k, "!"))")
    end
end
rm(dir; recursive = true, force = true)
isempty(fails) || error("n124_build_has_library_hooks: " * join(fails, "; "))
println("n124_build_has_library_hooks: OK")
