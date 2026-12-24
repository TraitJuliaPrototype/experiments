# times.jl <directory>: where a quick build after an edit spends its time: the parts of `_make_quick`, called one by one in a session
const TW_ONLY = true
ENV["ARMS"] = "build wait edit build"; include("script.jl")
el(name, f) = (t = time_ns(); r = f(); println(rpad(name, 58), round((time_ns() - t) / 1e6; digits = 0), " ms"); r)
const T = TraitWorld
include_string(Main, replace(edit, "21" => "77"), "REPL[1]"); push!(inputs, replace(edit, "21" => "77"))
main_ = Base.invokelatest(getglobal, Main, :main)
@eval function parts(statements_sent)
    src = el("the definitions `main` needs", () -> T._source_of(main_, Tuple{Vector{String}}, inputs))
    src = (:session, el("each method once", () -> T._last_definitions(src[2], Main)), src[3], src[4])
    roots = el("the packages it names", () -> T._roots(src))
    p = el("the prepared image, found and fresh", () -> T._find_prepared(roots))
    println("   ", length(p.held), " packages")
    dir = mktempdir(); mkpath(joinpath(dir, "src"))
    el("source and project", () -> (write(joinpath(dir, "src", "Main.jl"), T._quick_source(src)); write(joinpath(dir, "Project.toml"), T._quick_project(roots))))
    r = el("the check", () -> T.fully_typed_by_type(Base.signature_type(main_, (Vector{String},)); beside = T._error_report()))
    st = el("its instances as statements", () -> T._quick_statements(Any[Base.signature_type(main_, (Vector{String},)); T._error_report()]))
    held = Set(eachline(joinpath(p.dir, "statements")))
    asked = filter(!in(held), st)
    println("   ", length(st), " statements, ", length(asked), " not in the prepared image")
    new = joinpath(dir, "main")
    for (what, s) in ("none" => String[], "those" => asked, "none" => String[], "those" => asked)
        el("the image process, statements: $what", () -> begin
            q = T._image_process(T._QUICK_MAIN, joinpath(dir, "src", "Main.jl"), T._image(p), new, [abspath.(Base.load_path()); joinpath(dir, "Project.toml")], joinpath(dir, "log"))
            write(q.in, join(s, "\n")); close(q.in); success(q) || print(read(joinpath(dir, "log"), String))
        end)
        el("linked", () -> T._finish_image(new))
    end
    el("written", () -> T._write_program(joinpath(ARGS[1], "decay"), new, T._image(p), T._read_loaded("$new.loaded")[1]))
    el("julia started on the prepared image, nothing done", () -> run(`$(joinpath(Sys.BINDIR, "julia")) -J$(T._image(p)) --startup-file=no -e 0`))
    println("not found: ", count(startswith("missed"), eachline("$new.loaded")))
end
Base.invokelatest(parts, 1)
