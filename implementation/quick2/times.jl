# times.jl <directory>: where a quick build after an edit spends its time: the parts of `_make_quick`, called one by one in a session
const TW_ONLY = true
ENV["ARMS"] = "build edit build"; include("script.jl")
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
    r = el("the check", () -> fully_typed(main_, (Vector{String},)))
    st = el("its instances as statements", () -> T._quick_statements(Base.signature_type(main_, (Vector{String},))))
    println("   ", length(st), " statements, ", count(contains("Main."), st), " name the program's")
    held = Set(eachline(joinpath(p.dir, "statements")))
    println("   not in the prepared image's list: ", count(!in(held), st))
    new = joinpath(dir, "main")
    for (what, s) in ("none" => String[], "all" => st, "those not in the prepared list" => filter(!in(held), st), "none" => String[])
        el("the process, statements: $what", () -> begin
            q = T._image_process(T._QUICK_MAIN, joinpath(dir, "src", "Main.jl"), T._image(p), new, [abspath.(Base.load_path()); joinpath(dir, "Project.toml")], joinpath(dir, "log"))
            foreach(x -> println(q, x), s); close(q.in); success(q) || print(read(joinpath(dir, "log"), String))
        end)
        println("   object ", filesize("$new.o"))
        el("linked", () -> T._finish_image(new))
        println("   image ", filesize("$new.so"))
    end
    el("written", () -> T._write_program(joinpath(ARGS[1], "decay"), new, p, T._image(p)))
end
Base.invokelatest(parts, 1)
