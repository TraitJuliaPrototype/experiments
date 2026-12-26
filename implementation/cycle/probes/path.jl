# path.jl <package> <pattern>: the chain of backedges by which the load's invalidation reaches the first compiler instance that matches the pattern, shortest first.
const Cm = Base.Compiler
short(x, n = 230) = first(replace(string(x isa Core.CodeInstance ? Cm.get_ci_mi(x).specTypes : x isa Core.MethodInstance ? x.specTypes : x), r"\s+" => " "), n)
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1)
Core.eval(Main, :(import $(Symbol(ARGS[1])))); ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
let stack = Any[], best = Dict{String,Any}(), rx = Regex(ARGS[2]), i = 1, shown = 0
    # the log lists an instance after what it reaches or before? both orders are printed raw around the first hit
    pairs = Any[]; while i <= length(log); x = log[i]; if (x isa Core.CodeInstance || x isa Core.MethodInstance) && i < length(log) && log[i+1] isa Int32; push!(pairs, (x, Int(log[i+1]))); i += 2; else push!(pairs, (x, -1)); i += 1; end; end
    for (k, (x, d)) in enumerate(pairs)
        d < 0 && continue
        occursin(rx, short(x)) || continue
        # ancestors: walking back, the last entry at each smaller depth
        chain = Any[(x, d)]; dd = d; j = k - 1
        while j >= 1 && dd > 0; (y, e) = pairs[j]; e < 0 && break; if e < dd; push!(chain, (y, e)); dd = e; end; j -= 1; end
        # the root's edge: the next string
        m = k; while m <= length(pairs) && pairs[m][2] >= 0; m += 1; end
        println("PATH to ", short(x, 90), "   root cause ", m + 0 <= length(pairs) ? short(pairs[m][1], 150) : "", " | ", m > 1 ? short(pairs[m-1][1], 100) : "")
        for (y, e) in reverse(chain); println("   ", e, "  ", y isa Core.CodeInstance ? "code " : "inst ", short(y)); end
        shown += 1; shown >= 2 && break
    end
end
