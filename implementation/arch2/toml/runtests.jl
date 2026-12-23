# TOML's tests of the printer (stdlib/TOML/test/print.jl), on `Printer.print`; parsing is TOML's own
using Test
module TOMLShim
import TOML
const parse = TOML.parse
const print = Main.PRINTER.print
end
let src = read(joinpath(STD, "TOML/test/print.jl"), String)
    # `roundtrip` as in the suite's utils: parse, print, parse again, equal
    m = Module(:TOMLTests)
    Core.eval(m, :(using Test; const TOML = Main.TOMLShim))
    Core.eval(m, :(roundtrip(s) = (d = TOML.parse(s); io = IOBuffer(); TOML.print(io, d); isequal(TOML.parse(String(take!(io))), d))))
    @testset "TOML printer" begin Base.include_string(m, src, "toml_print.jl") end
end
