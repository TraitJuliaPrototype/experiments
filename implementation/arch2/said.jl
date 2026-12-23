# What the library says by itself while a piece's files load (names outside the surface, the definition's checks).    julia said.jl <piece> <files,>
using TraitWorld
piece, files = ARGS
for f in split(files, ',')
    io = IOBuffer()
    Base.with_logger(() -> include(joinpath(@__DIR__, piece, f)), Base.CoreLogging.SimpleLogger(io))
    println("FILE\t", f); println(String(take!(io)))
end
