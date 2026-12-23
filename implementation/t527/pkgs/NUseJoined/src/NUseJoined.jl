module NUseJoined; using TraitWorld, NTypes, NJoin; include("../../callers.jl"); for (f, x) in CALLS; precompile(f, (typeof(x),)); ask(f, x); end; end
