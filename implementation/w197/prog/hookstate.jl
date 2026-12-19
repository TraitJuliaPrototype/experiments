# w197 (W-197, E-634; open issue 312): what a process that loads the library has of the library's state, printed at the
# program's top level: in a session, in a trimmed build's process (the library from its image or its source, by
# `juliac-buildscript.jl` directly or through `make_executable`) and in a system image's process. Each line starts with
# `hookstate: `. With HOOKSTATE_EXIT=1 the process ends after the lines (`_exit`), so that a build's process is probed
# up to its program's load without compiling its output.
# - whether the library's `__init__` ran (its load callback is in Base.package_callbacks), and from where it loaded;
# - the runtime's hooks (`jl_library_hooks`, where the runtime has it) and the library module's mark;
# - the expansion hook's work: the methods `twice(x::Shape)` makes (a session: the kept forms and the forwarder);
# - the library's records of the memberships images activated (BaseTraits' among them): its cursor against the
#   runtime's list;
# - a member of a pattern used at the top level (`twice(Sq(2))`): whether the library holds its check's answer;
# - the callbacks and the error hints the library installed (each once).
using TraitWorld
const Libdl = Base.Libc.Libdl
@trait Shape begin
    area(x::Shape)::Float64
end
struct Sq{T}; s::T; end
area(q::Sq) = Float64(q.s)^2
@implement Shape Sq{T} where {T}
twice(x::Shape) = 2 * area(x)

hs(xs...) = (Core.println(Core.stderr, "hookstate: ", xs...); nothing)
const _RT = Libdl.dlopen("libjulia-internal"; throw_error = false)
rtsym(s) = _RT === nothing ? nothing : Libdl.dlsym(_RT, s; throw_error = false)

let pkg = Base.PkgId(TraitWorld), o = get(Base.pkgorigins, pkg, nothing)
    hs("process: generating output ", ccall(:jl_generating_output, Cint, ()), ", incremental ",
       Base.JLOptions().incremental, ", trim ", Base.JLOptions().trim)
    hs("loaded from: ", o === nothing || o.cachepath === nothing ? "source" : basename(dirname(o.cachepath)) * "/" * basename(o.cachepath))
    # the runtime's list of hooks where the runtime has it (the member hook installed); else the library's load callback,
    # which an image written by a process with the library installed also carries (the review of w197, F7, F12)
    let p = rtsym(:jl_library_hooks)
        hs("__init__ ran: ", p === nothing ? any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks) :
                                               (ccall(p, Any, ())::Core.SimpleVector)[2] !== nothing)
    end
    p = rtsym(:jl_is_library_module)
    hs("library module: ", p === nothing ? "unknown (no jl_is_library_module)" : ccall(p, Cint, (Any,), TraitWorld) != 0)
    p = rtsym(:jl_library_hooks)
    if p === nothing
        hs("hooks: unknown (no jl_library_hooks)")
    else
        h = ccall(p, Any, ())::Core.SimpleVector
        hs("hooks: ", join([string(h[i], "=", h[i+1] isa Bool ? h[i+1] : h[i+1] === nothing ? "none" : "installed")
                            for i in 1:2:length(h)], " "))
    end
    hs("methods of twice: ", length(methods(twice)))
    n = Int(ccall(:jl_activated_memberships_count, Csize_t, ()))
    hs("records: the library's cursor ", TraitWorld._ENTRY_CURSOR[], " of ", n, " activated memberships")
    v = try
        string(twice(Sq(2)))
    catch err
        "raised " * string(typeof(err))
    end
    hs("twice(Sq(2)) at the top level: ", v)
    a = lock(TraitWorld._CHECKED_LOCK) do
        [string(k[1], " ", v === nothing ? "passed" : "failed") for (k, v) in TraitWorld._CHECKED
         if k isa Tuple && k[2] === Shape && !(v isa TraitWorld.InProgress)]
    end
    hs("answers at Shape: ", isempty(a) ? "none" : join(a, ", "))
    hs("package callbacks of the library: ", count(f -> parentmodule(f) === TraitWorld, Base.package_callbacks))
    hh = Base.Experimental._hint_handlers
    ofl(x) = try parentmodule(x) === TraitWorld catch; false end
    hs("error hints of the library: ", sum(l -> count(p -> ofl(p.second), l), values(hh); init = 0))
end
if get(ENV, "HOOKSTATE_EXIT", "0") == "1"
    ccall(:_exit, Cvoid, (Cint,), 0)
end

function @main(args::Vector{String})::Cint
    println(Core.stdout, twice(Sq(length(args))))
    return Cint(0)
end
