# E-936, added later: what the library says by itself (a warning, a refusal) while a row's modules are defined, in warn mode and as written (enforced).
#     julia warned.jl <row…>
using TraitWorld
include("rows.jl")
for id in ARGS, mode in ("@warn_not_fully_typed", "@enforce_fully_typed")
    row = only(r for r in ROWS if (haskey(r, :file) ? r.file : r.id) == id)
    src = haskey(row, :file) ? Base.include(Module(), joinpath(@__DIR__, "../must-refuse/rows", row.file * ".jl")).package : row.pkg
    io = IOBuffer()
    box = Module(Symbol("Box_", id, "_", mode[2:5])); Core.eval(box, :(using TraitWorld))
    r = try
        Base.with_logger(() -> include_string(box, replace(src, "@enforce_fully_typed" => mode), "row_$id.jl"), Base.CoreLogging.SimpleLogger(io)); "defined"
    catch e; while e isa LoadError; e = e.error; end; "REFUSED " * sprint(showerror, e); end
    println("W\t$id\t$mode\t", first(replace(r, r"\s+" => " "), 700))
    println("L\t", first(replace(String(take!(io)), r"\s+" => " "), 1500))
end
