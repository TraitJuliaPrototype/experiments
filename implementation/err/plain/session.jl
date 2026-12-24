# a plain session: the methods of what the stage touches in a build, and what errors and messages print
using Logging
for (m, f) in ((Base, :showerror), (Base, :show), (Base, :print), (Base, :write), (Base.CoreLogging, :handle_message_nothrow), (Base.CoreLogging, :current_logger_for_env))
    ms = methods(getglobal(m, f)); println(f, " ", length(ms), " ", hash(sort!([string(x.sig, " ", basename(string(x.file)), ":", x.line) for x in ms])))
end
f(n) = n == 1 ? error("one") : n == 2 ? [1][3] : n == 3 ? Dict(1 => 2)[7] : n == 4 ? sqrt(-1.0) : n == 5 ? open("none") : n == 6 ? ("a" + 1) : parse(Int, "x")
for n in 1:7; try f(n) catch e; println(sprint(showerror, e)); println(typeof(e), " ", e); end; end
@info "a" x = 1; @error "b" exception = ErrorException("c")
println(code_typed(n -> try f(n) catch e; e end, (Int,))[1][2], " ", Base.infer_return_type(n -> try f(n) catch e; sprint(showerror, e) end, (Int,)))
