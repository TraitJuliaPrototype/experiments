# patch.jl: with PATCH=<file>:<function>[,<file>:<function>…], those functions of the stage's Compiler sources take the place of the built ones, so that a
# change of the check is measured before Julia is built with it (each compiled once here, on a program of one line)
let want = split(get(ENV, "PATCH", ""), ','; keepempty = false), src = joinpath(Sys.BINDIR, "..", "..", "Compiler", "src")
    for w in want
        file, name = split(w, ':')
        text = read(joinpath(src, file * ".jl"), String); n = 0
        for e in split(get(ENV, "SAYS", ""), ";;"; keepempty = false)      # SAYS=<text>=><text>;;…: said while it runs
            text = replace(text, Pair(String.(split(e, "=>"))...))
        end
        for m in eachmatch(Regex("^(?:function )?\\Q$name\\E\\(", "m"), text)
            ex, _ = Meta.parse(text, m.offset)
            Core.eval(CC, ex); n += 1
        end
        n == 0 && error("no definition of $name in $file")
    end
    if !isempty(want)
        unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
        k = CC.ClosedCheck(nothing); w = Base.get_world_counter(); f = (x::Vector{Any}) -> string(x[1], 1)
        CC.closed_errors!(k.tables)
        TW._in_compiler(Core.kwcall, w, (; keep = k, beside = Any[]), CC.closed_check, Any[Base.method_instance(f, (Vector{Any},))], w)
        TW._in_compiler(CC.closed_drop!, w, k, w)
    end
end
