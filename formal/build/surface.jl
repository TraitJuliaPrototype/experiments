# What a package's check reads (finding 1332, corrected by the main session): only what an exported or public function reaches.
#     julia --project=<TraitWorld> surface.jl
using TraitWorld
pre = "@enforce_fully_typed @trait_module\nstruct M end; struct S end; struct Vec{T}; a::T; b::T; end\n"
k = "function keep(x::T)::T where {T}; return x; end\nfunction pairit(x::T)::Vec{T} where {T}; return Vec(keep(x), x); end\nfunction keep(x::S)::M; return M(); end\n"
w = "bad(x::M)::Int = needsint(x)\nneedsint(x::Int)::Int = x\n"
for (i, (what, src, run)) in enumerate((
        ("1332: nothing exported", k, m -> m.pairit(m.S())), ("1332: `pairit` exported", "export pairit\n" * k, m -> m.pairit(m.S())),
        ("a wrong call, nothing exported", w, m -> m.bad(m.M())), ("... another function exported", "export good\ngood(x::Int)::Int = x\n" * w, m -> m.bad(m.M())),
        ("... reached by an exported one", "export good\ngood(x::M)::Int = bad(x)\n" * w, m -> m.bad(m.M())), ("... marked public", "public bad\n" * w, m -> m.bad(m.M()))))
    m = try; include_string(Main, "module W$i; using TraitWorld\n$pre$(src)end"); catch e; println(rpad(what, 34), "refused: ", replace(first(sprint(showerror, e), 110), '\n' => " | ")); continue; end
    println(rpad(what, 34), "passes; the run: ", try; string(Base.invokelatest(run, m)); catch e; string(nameof(typeof(e))); end)
end
