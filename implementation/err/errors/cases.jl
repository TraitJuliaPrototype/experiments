# The errors of criterion 1 to 5, each a case of one program: `cases.jl` is loaded by the session that checks and builds it
# (`check.jl`) and by the build's process.
module Cases
using TraitWorld
struct Plain <: Exception; msg::String; end                 # no `showerror` of its own
struct Named <: Exception; file::String; line::Int; end
Base.showerror(io::IO, e::Named) = print(io, "Named: ", e.file, " at line ", e.line)
struct Odd <: Exception; msg::String; what::Any; end        # a `showerror` no build can compile
Base.showerror(io::IO, e::Odd) = print(io, "Odd: ", e.msg, " (", uppercase(join(e.what, "-")), ")")
struct Holds <: Exception; x::Any; end                      # a field of any type, no `showerror`
struct Secret; key::String; end

@noinline raise(k::String, xs::Vector{Float64}, d::Dict{String,Int}) =
    k == "file" ? ncodeunits(read("no-such-file.csv", String)) :
    k == "argument" ? throw(ArgumentError("the group \"$(k)\" has $(length(xs)) values")) :
    k == "lazy" ? throw(ArgumentError(LazyString("at ", 3, " of ", :abc, " and ", 2.5, ", ", 'c', ", ", nothing))) :
    k == "error" ? error("a plain error, ", 3) :
    k == "bounds" ? Int(xs[length(xs) + 3]) :
    k == "bounds2" ? Int(reshape(xs, 1, :)[2, 7]) :
    k == "key" ? d["absent"] :
    k == "domain" ? Int(sqrt(xs[1] - 10.0)) :
    k == "inexact" ? Int(xs[2] + 0.5) :
    k == "inexact2" ? Int(UInt8(length(xs) + 300)) :
    k == "divide" ? div(1, length(xs) - 3) :
    k == "parse" ? parse(Int, "12x") :
    k == "overflow" ? Base.checked_mul(typemax(Int), length(xs)) :
    k == "dims" ? length(xs .+ [1.0, 2.0]) :
    k == "string" ? length(string("añb"[3])) :
    k == "plain" ? throw(Plain("said plainly")) :
    k == "named" ? throw(Named("a.csv", 7)) :
    k == "odd" ? throw(Odd("odd one", Any["x", "y"])) :
    k == "holds" ? throw(Holds(Secret("s3cret"))) :
    k == "keyany" ? throw(KeyError(Secret("s3cret"))) :
    k == "task" ? fetch(Threads.@spawn div(1, length(xs) - 3)) :
    k == "sync" ? (@sync begin; Threads.@spawn div(1, length(xs) - 3); Threads.@spawn error("second"); end; 0) :
    k == "assert" ? (@assert length(xs) == 4; 0) :
    k == "typeassert" ? (Base.inferencebarrier(1)::Any)::String |> length :
    k == "undefref" ? length(Vector{String}(undef, 2)[1]) :
    k == "eof" ? Int(read(IOBuffer(""), UInt8)) : 0

const KEYS = split("file argument lazy error bounds bounds2 key domain inexact inexact2 divide parse overflow dims string plain named odd holds keyany task sync assert typeassert undefref eof")
raise(k::String) = raise(k, [1.0, 2.0, 3.0], Dict("a" => 1))

# the handlers a user writes
function by_showerror(args::Vector{String})
    try raise(args[1]); catch e; print(stderr, "h1: "); showerror(stderr, e); println(stderr); return 1; end
    return 0
end
function by_sprint(args::Vector{String})
    try raise(args[1]); catch e; println(stderr, "h2: ", sprint(showerror, e)); return 1; end
    return 0
end
function by_msg(args::Vector{String})
    try raise(args[1]); catch e; e isa ArgumentError || rethrow(); println(stderr, "h3: ", e.msg); return 1; end
    return 0
end
function by_msg_any(args::Vector{String})                   # `.msg` of whatever was raised: an error without one raises in turn
    try raise(args[1]); catch e; println(stderr, "h4: ", e.msg); return 1; end
    return 0
end
function by_print(args::Vector{String})
    try raise(args[1]); catch e; println(stderr, "h5: ", e); return 1; end
    return 0
end
function by_rethrow(args::Vector{String})
    try raise(args[1]); catch e; println(stderr, "h6 cleans up"); rethrow(); end
    return 0
end
function by_rethrow_e(args::Vector{String})
    try raise(args[1]); catch e; e isa KeyError ? rethrow(ArgumentError("h7: no key")) : throw(e); end
    return 0
end
function by_interp(args::Vector{String})
    try raise(args[1]); catch e; println(stderr, "h8: $(e)"); return 1; end
    return 0
end
function by_log(args::Vector{String})
    @info "starting" case = args[1] n = 3
    try raise(args[1]); catch e; @error "it failed" exception = (e, catch_backtrace()); return 1; end
    @warn "nothing was raised"
    return 0
end
uncaught(args::Vector{String}) = (raise(args[1]); 0)
const HANDLERS = (; uncaught, by_showerror, by_sprint, by_msg, by_msg_any, by_print, by_rethrow, by_rethrow_e, by_interp, by_log)
# one program of them all: `all <handler> <case>`
function all(args::Vector{String})
    h, rest = args[1], args[2:2]
    h == "uncaught" ? uncaught(rest) : h == "by_showerror" ? by_showerror(rest) : h == "by_sprint" ? by_sprint(rest) :
    h == "by_msg" ? by_msg(rest) : h == "by_msg_any" ? by_msg_any(rest) : h == "by_rethrow" ? by_rethrow(rest) :
    h == "by_rethrow_e" ? by_rethrow_e(rest) : h == "by_print" ? by_print(rest) : h == "by_interp" ? by_interp(rest) :
    h == "by_log" ? by_log(rest) : 2
end
end
