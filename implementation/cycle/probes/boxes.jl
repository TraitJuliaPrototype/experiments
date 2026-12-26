# boxes.jl: the variables of the compiler's own functions that a closure captures and that are assigned more than once: each is a `Core.Box`, of no type, and what is called with it
# is a call that a package's method can meet (finding 1015). Lowering writes `Core.Box()`; a box written by hand has an argument.
const Cm = Base.Compiler
incomp(m::Module) = (while true; m === Cm && return true; p = parentmodule(m); p === m && return false; m = p; end)
isbox(x) = x isa Expr && ((x.head === :call && length(x.args) == 1 && (x.args[1] == GlobalRef(Core, :Box) || x.args[1] === Core.Box)) || any(isbox, x.args))
n = 0; seen = Set{String}()
Base.visit(Core.methodtable) do m
    m isa Method && incomp(m.module) && isdefined(m, :source) || return
    global n += 1; src = Base.uncompressed_ast(m); k = count(isbox, src.code); k == 0 || push!(seen, "$(m.module).$(m.name) $(basename(string(m.file))):$(m.line) $k")
end
foreach(s -> println("BOX ", s), sort!(collect(seen))); println("SUM boxes in ", length(seen), " of ", n, " methods of the compiler")
