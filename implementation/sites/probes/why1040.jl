# why1040.jl: ../../ended/ended.jl with Julia's log of invalidations around the build of the trimmed binary: what ends the check's answers (finding 1040)
using REPL
const FACTS = 0x20
const INPUTS = String[]
rootmod(m::Module) = (while true; p = parentmodule(m); (p === m || p === Main) && return m; m = p; end)
owner(ci) = (d = Core.Compiler.get_ci_mi(ci).def; d isa Method ? string(nameof(rootmod(d.module))) : "toplevel")
kind(ci) = ci.owner !== nothing ? "check" : (ci.flags & FACTS) != 0 ? "facts" : "plain"
function snapshot()
    out = IdDict{Core.CodeInstance,Bool}()
    Base.visit(Core.methodtable) do m
        for mi in Base.specializations(m)
            ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                out[ci] = ci.max_world == typemax(UInt)
                ci = isdefined(ci, :next) ? ci.next : nothing
            end
        end
    end
    return out
end
tally(xs) = (d = Dict{String,Int}(); for x in xs; d[x] = get(d, x, 0) + 1; end; join(("$k $v" for (k, v) in sort!(collect(d); by = last, rev = true)), ", "))
function main(file)
    steps = Tuple{String,String}[]
    for part in split("\n" * read(file, String), "\n#--")[2:end]; n, c = split(part, "\n"; limit = 2); push!(steps, (strip(n), c)); end
    snapshot(); before = snapshot()
    for (n, code) in steps
        code = replace(code, r"make_executable\((.*)\)" => s -> (a = s[17:end-1]; "make_executable(" * a * (occursin(";", a) ? ", " : "; ") * "session = copy(INPUTS))"))
        tr = occursin("trimmed binary", n); w0 = Base.get_world_counter(); log = tr ? ccall(:jl_debug_method_invalidation, Any, (Cint,), 1) : nothing
        r = redirect_stdio(; stdout = devnull) do; @timed try; Base.invokelatest(include_string, Main, code, "input"); catch e; println(stderr, "ERROR ", n, ": ", first(sprint(showerror, e), 6000)); end; end
        if tr; ccall(:jl_debug_method_invalidation, Any, (Cint,), 0); println("LOG ", length(log)); for (i, x) in enumerate(log); (x isa Union{Core.MethodInstance, Core.CodeInstance, Integer} && !(i < length(log) && log[i + 1] isa Union{String, Method})) && continue; println("LOG\t", typeof(x), "\t", first(replace(string(x isa Core.CodeInstance ? Core.Compiler.get_ci_mi(x) : x), r"\s+" => " "), 300)); end; end
        occursin("make_executable", code) || push!(INPUTS, code)
        now = snapshot(); valid = count(values(before))
        ended = Core.CodeInstance[ci for (ci, v) in before if v && ci.max_world != typemax(UInt)]
        born = Core.CodeInstance[ci for (ci, v) in now if !v && !haskey(before, ci)]
        println(join(("STEP", n, valid, length(ended), tally(owner.(ended)), tally(kind.(ended)), length(born), tally(owner.(born)), round(1e3r.compile_time), round(1e3r.recompile_time)), "\t"))
        if tr; println("OWNERS ended: ", tally([string(ci.owner isa Symbol ? ci.owner : nameof(typeof(ci.owner)), " worlds ", ci.max_world >= w0 ? "of the build" : "earlier") for ci in ended])); end
        for ci in ended; println("ENDED\t", n, "\t", owner(ci), "\t", kind(ci), "\t", first(replace(string(Core.Compiler.get_ci_mi(ci).specTypes), r"\s+" => " "), 220)); end
        before = snapshot(); flush(stdout)
    end
end
main(ARGS[1])
