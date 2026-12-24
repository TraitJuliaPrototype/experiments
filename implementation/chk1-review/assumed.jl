# chk1-review: @assume in packages with images: what is listed, counted, shown, and what the run-time assertion does.     assumed.sh
using TraitWorld, RShim, RUse
const TW = TraitWorld; const B = TW.Bounds
say(x...) = println(x...); err(f) = try f() catch e; first(sprint(showerror, e), 200) end
say("passed: RShim ", B.passed(RShim), " RUse ", B.passed(RUse), " rechecked ", B.RECHECKED[])
L = assumptions(RUse); say("listed: ", length(L)); foreach(a -> say("  ", a), L)
names_ = Set(a.method.name for a in L); say("not listed: ", [n for n in (:inbody, :inkw, :indefault, :ingen, :inmacro, :insplat, :inshort, :handed, :small) if !any(m -> occursin(string(n), string(m)), names_)])
say("a run at Int of the generated one: ", ingen(1)); say("listed after its run: ", any(a -> occursin("ingen", string(a.method.name)), assumptions(RUse)))
for (n, s) in ("Only_gen" => "using RShim: ingen\n@enforce_fully_typed @trait_module\nexport d\nfunction d(x::Int)::Int; return ingen(x); end", "Down" => "using RUse\n@enforce_fully_typed @trait_module\nexport d, e\nfunction d(x::T)::T where {T}; return u1(x); end\nfunction e(v::Vector{T})::Vector{T} where {T}; return srt(v); end")
    b = IOBuffer()
    Base.with_logger(Base.CoreLogging.SimpleLogger(b)) do
        redirect_stdio(stdout = stdout, stderr = stdout) do; include_string(Main, "module $n\nusing TraitWorld\n$s\nend") end
    end
    say("--- $n: what its end logs: ", repr(String(take!(b))))
    say(Base.invokelatest(() -> sprint(show, MIME"text/plain"(), check_bounds(getglobal(Main, Symbol(n))))))
end
say("--- the shim's own report"); say(err(() -> sprint(show, MIME"text/plain"(), check_bounds(RShim))))
say("--- the user's own report"); say(sprint(show, MIME"text/plain"(), check_bounds(RUse)))
say("--- builds_ahead(RShim)"); say(sprint(show, MIME"text/plain"(), builds_ahead(RShim)))
say("--- builds_ahead(RUse)"); say(sprint(show, MIME"text/plain"(), builds_ahead(RUse)))
say("small(1) ", small(1), "  small(3) ", err(() -> small(3))); lp(n) = (s = 0; for i in 1:n; s += small(i); end; s)
say("in a loop, inlined: ", lp(2), "  ", err(() -> lp(5)))
say("handed(1): ", err(() -> handed(1))); say("u2(1): ", err(() -> u2(1)))
say("check_assumptions(RUse): "); say(sprint(show, MIME"text/plain"(), check_assumptions(RUse)))
