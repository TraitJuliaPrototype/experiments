# the chains from a load's cause to the compiler's typeinf_local, one per cause
const Cm = Base.Compiler; short(x, n = 200) = first(replace(string(x isa Core.CodeInstance ? Cm.get_ci_mi(x).specTypes : x isa Core.MethodInstance ? x.specTypes : x), r"\s+" => " "), n)
log = ccall(:jl_debug_method_invalidation, Any, (Cint,), 1); for p in ARGS; Core.eval(Main, :(import $(Symbol(p)))); end; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
i = 1; run_ = Any[]
while i <= length(log); x = log[i]; global i
    if (x isa Core.CodeInstance || x isa Core.MethodInstance) && i < length(log) && log[i+1] isa Int32; push!(run_, (x, Int(log[i+1]))); i += 2; continue; end
    if x isa String && !isempty(run_)
        nc = count(t -> t[1] isa Core.CodeInstance ? occursin("Compiler", string(Cm.get_ci_mi(t[1]).def)) || occursin("ompiler.", string(Cm.get_ci_mi(t[1]).specTypes)) : occursin("ompiler.", string(t[1].specTypes)), run_)
        if nc > 30; println("CAUSE ", short(log[i-1], 160), "   ends ", length(run_), ", compiler ", nc); k = findfirst(t -> occursin(r"typeinf_local|abstract_eval_call|typeinf\)", short(t[1])), run_); k === nothing && (k = min(12, length(run_)))
            ch = Any[run_[k]]; dd = run_[k][2]; for j in k-1:-1:1; run_[j][2] < dd && (push!(ch, run_[j]); dd = run_[j][2]); end
            for (y, e) in reverse(ch)[1:min(end, 9)]; println("    ", e, "  ", short(y)); end; end
        empty!(run_); end
    i += 1; end
