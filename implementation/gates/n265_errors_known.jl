# Gate (findings 737, 738, stage err): a program's check knows the errors the program can raise (compiler §7.6, `closed_errors!`).
# 1. The handlers a user writes are fully typed: `showerror(io, e)`, `sprint(showerror, e)`, `e.msg`, `"$e"`, `rethrow`, a log message with the error.
# 2. What is raised is counted: an error thrown in a callee, one from a value of type `Any`, one of 80 types; a thrown value that is no error.
# 3. An error whose `showerror` no build can compile prints by name, and is said; one whose `showerror` is mended after it prints by it.
# 4. The session's own methods are as before: `showerror`'s, `current_logger_for_env`'s, `print`'s; a package's check does not ask.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n265_errors_known.jl
using TraitWorld
const TW = TraitWorld; const CC = Base.Compiler
bad = String[]; must(what, ok) = ok || push!(bad, what)
const FUNS = Any[(Base, :showerror), (Base, :show), (Base, :print), (Base, :write), (Base, :try_yieldto), (Base.CoreLogging, :current_logger_for_env), (Base.CoreLogging, :handle_message_nothrow)]
methods_of() = [(f, Set(objectid.(methods(getglobal(m, f))))) for (m, f) in FUNS]
const BEFORE = methods_of()
module P
struct Mine <: Exception; msg::String; end
struct Said <: Exception; n::Int; end
Base.showerror(io::IO, e::Said) = print(io, "said ", e.n)
struct Odd <: Exception; msg::String; what::Any; end
Base.showerror(io::IO, e::Odd) = print(io, "odd ", uppercase(join(e.what)))
const ANY = Ref{Any}(Mine("kept"))
@noinline raise(n::Int, d::Dict{String,Int}) = n == 1 ? throw(Mine("a")) : n == 2 ? throw(Said(3)) : n == 3 ? d["x"] : n == 4 ? throw(ArgumentError(LazyString("n is ", n))) : n == 5 ? throw(ANY[]) : n
raise(n::Int) = raise(n, Dict("a" => 1))
h_showerror(n::Int) = try raise(n) catch e; showerror(stderr, e); 1 end
h_sprint(n::Int) = try raise(n) catch e; println(stderr, "x: ", sprint(showerror, e)); 1 end
h_msg(n::Int) = try raise(n) catch e; e isa ArgumentError || rethrow(); println(stderr, "x: ", e.msg); 1 end
h_msgs(n::Int) = try raise(n) catch e; println(stderr, "x: ", e.msg); 1 end
h_string(n::Int) = try raise(n) catch e; println(stderr, "x: $e"); 1 end
h_throw(n::Int) = try raise(n) catch e; e isa KeyError && throw(Mine("no key")); throw(e) end
h_log(n::Int) = (@info "starts" n; try raise(n) catch e; @error "failed" exception = (e, catch_backtrace()); 1 end)
h_text(n::Int) = try n == 1 ? throw("a text") : raise(n) catch e; showerror(stderr, e); 1 end
h_odd(n::Int) = try n == 1 ? throw(Odd("o", Any["x"])) : raise(n) catch e; showerror(stderr, e); 1 end
for k in 1:80
    T = Symbol(:E, k); @eval struct $T <: Exception; x::Int; end; @eval Base.showerror(io::IO, e::$T) = print(io, $(string(T)), " ", e.x)
end
@eval many(n::Int) = $(foldr((k, r) -> :(n == $k ? throw($(Symbol(:E, k))(n)) : $r), 1:80; init = 0))
h_many(n::Int) = try many(n) catch e; showerror(stderr, e); 1 end
end
const REPORT = (TW._build_base(); Tuple{typeof(Base.invokelatest(getglobal, Base, :_built_report)),Exception})
rep(f) = TW.fully_typed_by_type(Tuple{typeof(f),Int}; beside = Any[REPORT])
for f in (P.raise, P.h_showerror, P.h_sprint, P.h_msg, P.h_msgs, P.h_string, P.h_throw, P.h_log, P.h_text, P.h_many)
    r = rep(f)
    must("$f is fully typed:\n$(sprint(show, MIME"text/plain"(), r))", isfullytyped(r)); must("$f prints no error by name: $(first.(r.by_name))", isempty(r.by_name))
end
r = rep(P.h_odd); must("h_odd is fully typed", isfullytyped(r)); must("Odd prints by name: $(first.(r.by_name))", first.(r.by_name) == Any[P.Odd])
@eval P Base.showerror(io::IO, e::Odd) = print(io, "odd ", e.msg)
r = rep(P.h_odd); must("Odd mended: $(first.(r.by_name))", isfullytyped(r) && isempty(r.by_name))
must("the session's methods are as before", all(((f, s),) -> s ⊆ (Set(objectid.(methods(getglobal(FUNS[findfirst(x -> x[2] === f, FUNS)][1], f))))), BEFORE))
must("no method of theirs is Base's new one", !any(m -> endswith(string(m.file), "build_errors.jl"), Iterators.flatten(methods(getglobal(m, f)) for (m, f) in FUNS)))
must("a package's check does not ask", !isfullytyped(fully_typed(P.h_showerror, (Int,); package = true)))
isempty(bad) || (foreach(println, bad); println("n265: FAILED"); exit(1))
println("n265: OK")
