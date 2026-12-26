# chk1-review: one program, checked several times in a session under other names: the verdicts, and what Julia says of the conversion.
using TraitWorld; const TW = TraitWorld
unwrap(e) = e isa LoadError ? unwrap(e.error) : e
function verdict(M, T, body)
    try Base.with_logger(() -> include_string(Main, "module $M\nusing TraitWorld\n@enforce_fully_typed @trait_module\n@trait $T begin\nvc(x::$T)::Int = 1\nend\n@implement $T Int64 begin end\nexport $T, vc, g\n$body\nend"), Base.CoreLogging.NullLogger()); "pass"
    catch e; e = unwrap(e); e isa TW.PackageCheckError ? "refused" : "ERROR " * first(sprint(showerror, e), 150) end
end
for (i, T) in enumerate(["Va", "Vb", "Vc", "Vc", "Vd"])
    v = verdict("Y$i", T, ARGS[1] == "nothing" ? "g(x::Int)::$T = nothing" : ARGS[1] == "string" ? "g(x::Int)::$T = \"a\"" : "f() = 1\ng(x::Int)::Int = f(x)")
    N = getglobal(getglobal(Main, Symbol("Y$i")), Symbol(T))
    println(ARGS[1], " ", i, " ", T, " ", v, "; methods of convert to it from Nothing: ", [string(m.sig) for m in Base.invokelatest(methods, convert, Tuple{Type{N}, Nothing})] |> x -> first(string(x), 200),
            "; infers ", Base.invokelatest(Base.infer_return_type, convert, Tuple{Type{N}, Nothing})); flush(stdout)
end
