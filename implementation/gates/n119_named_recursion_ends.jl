# Gate (compiler §7.6, C-194; open issue 302): a build's queue ends at every recursion over growing types. It follows
# an instance an invoke names only where the instance is no more complex than the instance of its method that
# reached it, as inference limits a recursion, so a recursion that grows a tuple's length, a type's nesting, a union
# or an integer parameter, directly or through another method, names no instance the queue follows without end.
# Each case in a process of its own, under 3 GB and 120 s (`../w194/guard.jl`):
# - the statement of Julia's `Compiler/test/inference.jl` that runs `typeinf_ext_toplevel` on JuliaLang/julia#57873's
#   recursion, read from the file with the method it compiles (the expressions that name `tt57873`), and its test;
# - each shape of `../w194/shapes.jl` (len, len8, len64, nest, ref, union, val, mutual, vararg) through
#   `typeinf_ext_toplevel`, plainly and as a trimmed build's queue (TRIM_SAFE); `len8` and `len64` stop at a tuple of
#   length 8 and 64, and each leaves at most as many instances of its method as the other: the count does not grow with
#   the length.
#     julia n119_named_recursion_ends.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const W = let p = joinpath(@__DIR__, "..", "w194"); isdir(p) ? p : @__DIR__ end
include(joinpath(W, "guard.jl"))
fails = String[]

# (1) the statement of Compiler/test/inference.jl, with the method it compiles, read from the file and evaluated in a
# process of its own, in a module with the test file's names (`Test`, `Compiler`)
let path = joinpath(TREE, "Compiler", "test", "inference.jl")
    isfile(path) || (path = joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "Compiler", "test", "inference.jl"))
    script = tempname() * ".jl"
    write(script, """
    using Test
    path = $(repr(path))
    top = Meta.parseall(read(path, String); filename = path)
    body = only(filter(x -> x isa Expr && x.head === :module, top.args)).args[3].args
    names(x) = x isa Symbol ? Symbol[x] : x isa Expr ? reduce(vcat, map(names, x.args); init = Symbol[]) : Symbol[]
    M = Module(:n119)
    Core.eval(M, :(using Test; const Compiler = Base.Compiler))
    ts = Test.DefaultTestSet("n119")
    Test.push_testset(ts)
    picked = 0; line = 0; lnn = nothing
    for st in body
        st isa LineNumberNode && (global lnn = st; continue)
        st isa Expr && :tt57873 in names(st) || continue
        global picked += 1
        occursin("typeinf_ext_toplevel", string(st)) && lnn !== nothing && (global line = lnn.line)
        Core.eval(M, Expr(:toplevel, lnn, st))
    end
    Test.pop_testset()
    println("statement at line ", line, ", ", picked, " expressions naming tt57873")
    ok = picked == 2 && line > 0 && length(ts.results) == 1 && only(ts.results) isa Test.Pass
    println(ok ? "statement: passed" : "statement: \$(ts.results)")
    exit(ok ? 0 : 1)
    """)
    status, peak, dt, out = guarded(`$J --startup-file=no $script`; rss_mb = 3000, seconds = 120)
    lines = split(out, '\n')
    at = filter(l -> startswith(l, "statement at"), lines)
    verdict = filter(l -> startswith(l, "statement:"), lines)
    println("inference.jl (#57873): ", status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB; ",
            isempty(at) ? "" : last(at), "; ", isempty(verdict) ? "no verdict" : last(verdict))
    status === :ok || (println(join(last(lines, 10), '\n')); push!(fails, "inference.jl's #57873 statement ($status after $(round(dt, digits = 1)) s, peak $peak MB)"))
end

# (2) the shapes, plainly and as a trimmed build's queue
counts = Dict{String,Int}()
for mode in ("plain", "trim"), shape in ("len", "len8", "len64", "nest", "ref", "union", "val", "mutual", "vararg")
    status, peak, dt, out = guarded(`$J --startup-file=no $(joinpath(W, "shapes.jl")) $shape $(mode == "trim" ? "trim" : "")`;
                                    rss_mb = 3000, seconds = 120)
    m = match(r"(\d+) instances of its methods", out)
    n = m === nothing ? -1 : parse(Int, m[1])
    counts["$mode $shape"] = n
    println(rpad("$mode $shape", 14), status, ", ", round(dt, digits = 1), " s, peak ", peak, " MB, ", n, " instances")
    status === :ok || push!(fails, "$mode $shape ($status after $(round(dt, digits = 1)) s, peak $peak MB)")
end
for mode in ("plain", "trim")
    a, b = counts["$mode len8"], counts["$mode len64"]
    a >= 0 && b >= 0 && b > a && push!(fails, "$mode: len64 leaves $b instances, len8 $a: the count grows with the length")
end

isempty(fails) || error("n119_named_recursion_ends: " * join(fails, "; "))
println("n119_named_recursion_ends: OK")
