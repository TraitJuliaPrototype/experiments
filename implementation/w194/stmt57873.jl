# W-194 (gate n119, E-619): the statement of Julia's `Compiler/test/inference.jl` that runs `typeinf_ext_toplevel` on
# JuliaLang/julia#57873's recursion, read from the file with the method it compiles (the top-level expressions of the
# test module that name `tt57873`), and evaluated in a module with the test file's names (`Test`, `Compiler`), its
# `@test` in a test set. Exits 0 where the statement ran and its test passed.
#     julia --startup-file=no stmt57873.jl <Compiler/test/inference.jl>
using Test
using Base.ScopedValues: @with
path = ARGS[1]
top = Meta.parseall(read(path, String); filename = path)
body = only(filter(x -> x isa Expr && x.head === :module, top.args)).args[3].args
names(x) = x isa Symbol ? Symbol[x] : x isa Expr ? reduce(vcat, map(names, x.args); init = Symbol[]) : Symbol[]
M = Module(:n119)
Core.eval(M, :(using Test; const Compiler = Base.Compiler))
ts = Test.DefaultTestSet("n119")
picked = 0; line = 0; lnn = nothing
for st in body
    global picked, line, lnn
    st isa LineNumberNode && (lnn = st; continue)
    st isa Expr && :tt57873 in names(st) || continue
    picked += 1
    occursin("typeinf_ext_toplevel", string(st)) && lnn !== nothing && (line = lnn.line)
    t = time()
    @with Test.CURRENT_TESTSET => ts Test.TESTSET_DEPTH => 1 Core.eval(M, Expr(:toplevel, lnn, st))
    println("evaluated line ", lnn === nothing ? 0 : lnn.line, " in ", round(time() - t, digits = 2), " s"); flush(stdout)
end
println("statement at line ", line, ", ", picked, " expressions naming tt57873")
ok = picked == 2 && line > 0 && ts.n_passed == 1 && isempty(ts.results)
println(ok ? "statement: passed" : "statement: $(ts.n_passed) passed, $(ts.results)")
exit(ok ? 0 : 1)
