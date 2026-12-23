module NUse; using TraitWorld, NTypes; include("../../callers.jl"); for (f, x) in CALLS; precompile(f, (typeof(x),)); ask(f, x); end; end
