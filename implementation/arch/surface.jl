# E-936, added later: the surface faults (`rule N: …`) and the ambiguity warnings the library itself gives while a row is defined, as written and repaired.
#     SETTING=off julia surface.jl
using TraitWorld
include("rows.jl")
function told(id, row, good)
    src = haskey(row, :file) ? Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows", row.file * ".jl")).package : row.pkg
    good && for (a, b) in row.fix; src = replace(src, a => b); end
    io = IOBuffer(); box = Module(Symbol("Box_", id, good)); Core.eval(box, :(using TraitWorld))
    err = Pipe(); Base.link_pipe!(err; reader_supports_async = true, writer_supports_async = true)
    r = redirect_stderr(err) do
        try Base.with_logger(() -> include_string(box, replace(src, "@enforce_fully_typed" => "@warn_not_fully_typed"), "row.jl"), Base.CoreLogging.SimpleLogger(io)); "defined"
        catch e; while e isa LoadError; e = e.error; end; "REFUSED " * first(replace(sprint(showerror, e), r"\s+" => " "), 200); end
    end
    close(err.in); s = String(take!(io)) * read(err, String)
    strip_(x) = replace(x, r"Main\.Box_\w+?(true|false)\." => "", r"Box_\w+?(true|false)\." => "", r"#\d+" => "#")
    return r, unique(strip_.(vcat([m.match for m in eachmatch(r"rule \d+: [^\n]*", s)], [m.match for m in eachmatch(r"WARNING: [^\n]*", s)])))
end
for row in ROWS
    id = haskey(row, :file) ? row.file : row.id
    (r, b) = told(id, row, false); (r2, g) = told(id, row, true)
    println("T\t$id\t", length(b), "\t", length(g), "\tnew: ", join(first.(setdiff(b, g), 220), " || "), "\t", r == "defined" ? "" : r, r2 == "defined" ? "" : " TWIN " * r2)
end
