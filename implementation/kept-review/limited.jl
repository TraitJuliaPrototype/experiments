# limited.jl [case ...]: does the note that code read the program's members reach a caller through frames that inference limited, which keep neither code nor a
# record? `one` makes a Pet{Int} alone, `two` a Pet{String} too. The second's answer after the first, and after `one` kept code, against one from nothing.
using TraitWorld
const TW = TraitWorld; const CC = Core.Compiler
const HEAD = quote
    using TraitWorld
    @trait Animal begin
        legs(::Self)::Int
    end
    struct Pet{T}; x::T; end
    legs(::Pet{T}) where {T} = 4::Int
    @implement Animal Pet{T} where {T}
    const R = Ref{Animal}()
    loud(::Pet{Int}) = 1; loud(::Pet{String}) = Base.inferencebarrier(1)
    one(args::Vector{String}) = (R[] = Pet(1); println(use(length(args))); 0)
    two(args::Vector{String}) = (R[] = Pet(1); length(args) > 9 && (R[] = Pet("a")); println(use(length(args))); 0)
end
rt(f, T) = Core.Compiler.return_type(f, T)
const CASES = [
  "called" => quote
    aux(t::Tuple{Int}, n::Int) = 0
    aux(t::Tuple, n::Int) = n > 5 ? loud(R[]) : f(t, n - 1)
    f(t::Tuple, n::Int) = length(t) == 6 ? 0 : n == 3 ? aux(t, n) : f((t..., 1), n - 1)
    top(n::Int) = f((1,), n); use(n::Int) = top(n) + 1 end,
  "return_type" => quote
    aux(t::Tuple{Int}, n::Int) = 0
    aux(t::Tuple, n::Int) = n > 5 ? loud(R[]) : f(t, n - 1)
    f(t::Tuple, n::Int) = length(t) == 6 ? 0 : n == 3 ? aux(t, n) : f((t..., 1), n - 1)
    top(n::Int) = Vector{Core.Compiler.return_type(f, Tuple{Tuple{Int}, Int})}(undef, n); use(n::Int) = (v = top(n); isempty(v) ? 0 : v[1] + 1) end,
  "one method" => quote
    aux(t::Tuple, n::Int) = length(t) == 1 ? 0 : n > 5 ? loud(R[]) : f(t, n - 1)
    f(t::Tuple, n::Int) = length(t) == 6 ? 0 : n == 3 ? aux(t, n) : f((t..., 1), n - 1)
    top(n::Int) = Vector{Core.Compiler.return_type(f, Tuple{Tuple{Int}, Int})}(undef, n); use(n::Int) = (v = top(n); isempty(v) ? 0 : v[1] + 1) end,
  "an edge apart" => quote
    r(t, n) = n > 5 ? loud(R[]) : p(t, n - 1)
    r(t::Tuple{Int}, n) = p(t, n - 1); r(t::Tuple{Int,Int}, n) = p(t, n - 1)
    p(t::Tuple, n::Int) = length(t) == 6 ? 0 : r((t..., 1), n)
    top(n::Int) = Vector{Core.Compiler.return_type(p, Tuple{Tuple{Int}, Int})}(undef, n); use(n::Int) = (v = top(n); isempty(v) ? 0 : v[1] + 1) end,
  "a cycle by return_type" => quote
    g(t::Int, n::Int) = n == 0 ? 0 : h(t, n)
    h(t::Int, n::Int) = n > 5 ? loud(R[]) : g(t, n - 1)
    top(n::Int) = Vector{Core.Compiler.return_type(g, Tuple{Int, Int})}(undef, n); use(n::Int) = (v = top(n); isempty(v) ? 0 : v[1] + 1) end,
  "at a constant" => quote
    g(t::Int, n::Int) = n == 0 ? 0 : t == 1 ? h(t, n) : 0
    h(t::Int, n::Int) = n > 5 ? loud(R[]) : g(t, n - 1)
    top(n::Int) = Vector{Core.Compiler.return_type(q, Tuple{Int})}(undef, n); q(n) = g(1, n); use(n::Int) = (v = top(n); isempty(v) ? 0 : v[1] + 1) end,
]
verdict(f) = (r = Base.invokelatest(fully_typed, f, (Vector{String},)); isfullytyped(r))
keeping!(on) = isdefined(TW, :_KEEP_CHECKS) && (TW._KEEP_CHECKS[] = on)
nothing_kept(f) = (TW._drop_kept_checks!(); keeping!(false); r = verdict(f); TW._drop_kept_checks!(); keeping!(true); r)
if isempty(ARGS)
    cs = [run(pipeline(ignorestatus(`timeout 200 $(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(@__FILE__) $(c[1])`); stderr = stdout); wait = false) for c in CASES]; foreach(wait, cs)
    exit()
end
io = IOBuffer()
let (name, ex) = only(c for c in CASES if c[1] == ARGS[1])
    m = Module(:L); for q in (HEAD, ex), s in q.args; Core.eval(m, s); end; g(s) = Base.invokelatest(getglobal, m, s)
    a = verdict(g(:one)); b = verdict(g(:two)); nb = nothing_kept(g(:two)); na = nothing_kept(g(:one))
    println(io, rpad(name, 26), "one: ", a, " from nothing ", na, ";  two: ", b, " from nothing ", nb, b == nb && a == na ? "" : "    <<<<<<<< DIFFERENT")
    for s in (:top, :use, :f, :aux, :p, :r, :g, :h), me in (Base.invokelatest(isdefined, m, s) ? methods(g(s)) : ()), mi in Base.specializations(me)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            ci.owner === nothing || println(io, "      ", isdefined(TW, :_KEPT_FOR_NONE) && ci.owner === TW._BUILD_BASE ? "KEPT " : "own  ", s, Base.unwrap_unionall(mi.specTypes).parameters[2:end], "::", ci.rettype)
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    a = verdict(g(:one))
    for s in (:top, :use), me in methods(g(s)), mi in Base.specializations(me)
        ci = isdefined(mi, :cache) ? mi.cache : nothing
        while ci !== nothing
            ci.owner === nothing || println(io, "      after one: ", isdefined(TW, :_KEPT_FOR_NONE) && ci.owner === TW._BUILD_BASE ? "KEPT " : "own  ", s, "::", ci.rettype, " ", ci.max_world == typemax(UInt) ? "holds" : "ended")
            ci = isdefined(ci, :next) ? ci.next : nothing
        end
    end
    isdefined(TW, :_KEPT_FOR_NONE) && println(io, "      kept for none: ", [mi.def.name for mi in TW._KEPT_FOR_NONE if mi.def.module === m])
end
print(String(take!(io))); flush(stdout); ccall(:_exit, Cvoid, (Cint,), 0)
