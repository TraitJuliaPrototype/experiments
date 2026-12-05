# E-547: the last image stage under the test bed. Forgets the policy every method instance cached
# (so the compiler's methods take the switch's policy), then runs the stage's own script.
n = 0
Base.visit(Core.methodtable) do m
    for mi in Base.specializations(m)
        ccall(:jl_mi_policy_clear, Cvoid, (Any,), mi); global n += 1
    end
end
println("e547 gen: policy cleared on ", n, " method instances; compiler by facts: ",
        ccall(:jl_compiler_by_facts, Cint, ()), ", build mode: ", ccall(:jl_compiler_by_facts_build, Cint, ()))
# the switch for owner-only constructors is read once; the base image holds the value its build read
isdefined(Base.Compiler, :owner_only_types_v) && setglobal!(Base.Compiler, :owner_only_types_v, Int8(-1))
# W-175: with E548_BASE_OWNER_ONLY=<file of qualified names>, Base and every submodule of it take the scope option
# owner_only (bit 64), and the names in the file (those packages extend, by the census) are declared public first
let f = get(ENV, "E548_BASE_OWNER_ONLY", "")
    if !isempty(f)
        npub = 0
        for line in eachline(f)
            parts = split(strip(line), ".")
            length(parts) >= 2 || continue
            m = getglobal(Main, Symbol(parts[1]))
            for p in parts[2:end-1]; m = getglobal(m, Symbol(p)); end
            m isa Module && m !== Core || continue
            Core.eval(m, Expr(:public, Symbol(parts[end]))); npub += 1
        end
        nmod = Ref(0)
        function close_module!(m::Module, seen)
            m in seen && return; push!(seen, m)
            ccall(:jl_set_module_trait_option, Cvoid, (Any, Cint, Cint), m, 64, 1); nmod[] += 1
            for n in names(m; all = true)
                isdefined(m, n) || continue
                v = getglobal(m, n)
                v isa Module && parentmodule(v) === m && v !== m && close_module!(v, seen)
            end
        end
        close_module!(Base, Set{Module}())
        println("w175 gen: ", npub, " names declared public; owner_only on ", nmod[], " modules of Base")
    end
end
# E-548: the signatures an empty session's start compiles (its --trace-compile file), compiled here so that
# the image holds their code
let f = get(ENV, "E548_START_PRECOMPILE", "")
    if !isempty(f)
        ok = 0; bad = 0
        for line in eachline(f)
            i = findfirst("precompile(", line)
            i === nothing && continue
            try
                Core.eval(Main, Meta.parse(line[first(i):end])) ? (ok += 1) : (bad += 1)
            catch
                bad += 1
            end
        end
        println("e548 gen: the start's signatures compiled: ", ok, ", not: ", bad)
    end
end
include(ENV["E547_GENERATE_PRECOMPILE"])
