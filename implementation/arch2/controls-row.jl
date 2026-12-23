# what controls.jl and controls2.jl share: a source made a checked module, its verdicts printed
using TraitWorld
one(s, n) = first(replace(string(s), r"\s+" => " "), n)
quiet(f) = Base.with_logger(f, Base.CoreLogging.NullLogger())
# (a short definition with a declared result and a `where` is written long; what is no method of Base's is made public, so that it is an entry)
long(l) = (m = match(r"^([\w.!]+\(.*?\)::.*? where \{.*?\}) = (.*)$", l); m === nothing ? l : "function $(m[1])\nreturn $(m[2])\nend")
publics(src) = unique(m[1] for m in eachmatch(r"^(\w+)\("m, src))
function row(cause, variant, src; pre = "")
    ex = publics(src); src = join(long.(split(src, '\n')), "\n"); isempty(ex) || (src = "export " * join(ex, ", ") * "\n" * src)
    pre == "" || quiet(() -> include_string(Main, pre))
    n = Symbol("Ctl", length(DONE)); push!(DONE, n)
    try quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n@warn_not_fully_typed @trait_module\n$src\nend"))
    catch e; println(cause, "\t", variant, "\tdoes not load: ", one(sprint(showerror, e), 300)); return; end
    r = Base.invokelatest(() -> check_bounds(getglobal(Main, n)))
    bad = [v for v in r.verdicts if v.verdict !== :pass]
    println(cause, "\t", variant, "\t", isempty(bad) ? "PASS" : "refused " * join(unique(String(v.method.name) for v in bad), " "), "\t", length(r.verdicts))
    for f in first(unique(f -> string(f.what), vcat([v.faults for v in bad]...)), 4); println("\t\t\t", f.kind, "\t", one(f.what, 260)); end
end
const DONE = Symbol[]
