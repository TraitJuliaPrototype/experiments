# With no `Option` in the program: which calls does Julia know less about once Base has the type's methods?
#     julia widen.jl <option.jl> <groups: all, or nosession>
# Every method instance that has compiled code (the compiler, Base, the packages of the demonstration session and what that session ran) is
# inferred twice, in the world before the methods and in the world after; a call is counted where its result is wider after. Then each of the
# file's definitions is taken alone in its order, over the instances that lost, to say whose the loss is.
const FILE = ARGS[1]
const SESSION = get(ARGS, 2, "") != "nosession"
if SESSION
    cd(mktempdir()); cp(joinpath(@__DIR__, "..", "..", "ux1", "data", "visit1.csv"), "visit1.csv")
    for p in split(read(joinpath(@__DIR__, "..", "..", "sch", "sessions", "target.jl"), String), r"^#-- "m)[2:end]
        name, body = split(p, '\n'; limit = 2)
        startswith(name, "7 one function") && break
        redirect_stdout(() -> include_string(Main, replace(body, "Option{Float64}" => "Union{Missing, Float64}"), "REPL[1]"), devnull)
    end
end
const C = Base.Compiler
world() = Base.get_world_counter()
# the instances, by owner
const MIS = Core.MethodInstance[]
function each(m::Method)
    for mi in Base.specializations(m)
        isdefined(mi, :cache) && Base.unwrap_unionall(mi.specTypes) isa DataType && push!(MIS, mi)
    end
end
Base.visit(each, Core.methodtable)
function owner(m::Module)
    while true
        nameof(m) === :Compiler && return "the compiler"
        (m === Base || parentmodule(m) === m) && break
        m = parentmodule(m)
    end
    m === Core || m === Base ? "Base" : m === Main ? "the session" : string(nameof(m))
end
function infer(mi, w)
    interp = C.NativeInterpreter(w)
    f = try C.typeinf_frame(interp, mi, false) catch; nothing end
    f === nothing ? nothing : (f.src.code, copy(f.src.ssavaluetypes), f.bestguess)
end
wide(@nospecialize t) = C.widenconst(t)
iscall(@nospecialize x) = x isa Expr && (x.head === :call || x.head === :(=) && iscall(x.args[2]))
# (calls, widened, constants lost, the widened ones)
function compare(a, b)
    (a === nothing || b === nothing || length(a[2]) != length(b[2])) && return nothing
    n = wd = c = 0; what = Any[]
    for i in eachindex(a[1])
        iscall(a[1][i]) || continue
        n += 1; x, y = a[2][i], b[2][i]
        # (a type with a free variable is made anew by each inference: the same where it reads the same)
        if !(wide(y) <: wide(x)); string(wide(x)) == string(wide(y)) && continue; wd += 1; push!(what, (i, a[1][i], wide(x), wide(y)))
        elseif x isa Core.Const && !(y isa Core.Const) && y !== Union{}; c += 1; push!(what, (i, a[1][i], x, y)); end
    end
    return (n, wd, c, what)
end
println("julia ", VERSION, " ", first(Base.GIT_VERSION_INFO.commit, 10), ", ", length(MIS), " instances", SESSION ? ", after the demonstration session's steps 1 to 6" : "")
const W0 = world()
const before = Dict{Core.MethodInstance,Any}(mi => infer(mi, W0) for mi in MIS)
const exprs = [e for e in Meta.parseall(read(FILE, String); filename = FILE).args if !(e isa LineNumberNode)]
const worlds = UInt[]
# (the control first: a method of `==` for one type of its own)
Core.eval(Main, :(struct Apart; x::Int; end)); Core.eval(Main, :(Base.:(==)(a::Apart, b::Apart) = a.x == b.x)); const WC = world()
Base.invokelatest() do
    for e in exprs; Core.eval(Base, e); push!(worlds, world()); end
end
const W1 = world()
function run(w)
    tot = Dict{String,Vector{Int}}(); lost = Tuple{Core.MethodInstance,Any}[]; not = 0
    for mi in MIS
        r = compare(before[mi], infer(mi, w))
        r === nothing && (not += before[mi] === nothing ? 0 : 1; continue)
        t = get!(() -> zeros(Int, 5), tot, owner(mi.def.module))
        t .+= (1, r[1], r[2], r[3], r[2] + r[3] > 0)
        r[2] + r[3] > 0 && push!(lost, (mi, r[4]))
    end
    println(lpad("instances", 10), lpad("calls", 9), lpad("widened", 9), lpad("const lost", 12), lpad("instances", 11), "  whose")
    for (k, t) in sort(collect(tot); by = p -> -p[2][2]); t[5] == 0 && k ∉ ("Base", "the compiler", "the session") || println(lpad(t[1], 10), lpad(t[2], 9), lpad(t[3], 9), lpad(t[4], 12), lpad(t[5], 11), "  ", k); end
    s = sum(values(tot)); println(lpad(s[1], 10), lpad(s[2], 9), lpad(s[3], 9), lpad(s[4], 12), lpad(s[5], 11), "  in all; ", not, " more instances with another number of statements")
    return lost
end
println("THE CONTROL: one method `==(::Apart, ::Apart)` more"); const chance = Set((mi, w[1]) for (mi, what) in run(WC) for w in what)
println("\nTHE FILE'S DEFINITIONS (those of the control, inferred another way the second time, taken out below)"); const lost = [(mi, filter(w -> (mi, w[1]) ∉ chance, what)) for (mi, what) in run(W1)]
# whose: the first definition after which the call is wider
label(e) = first(replace(string(Base.remove_linenums!(deepcopy(e))), r"\s+" => " "), 110)
const by = Dict{Int,Int}()
for (mi, what) in lost
    for (i, _, _, y) in what
        for (k, w) in enumerate(worlds)
            r = infer(mi, w); r === nothing && continue
            if any(q -> q[1] == i, compare(before[mi], r)[4]); by[k] = get(by, k, 0) + 1; break; end
        end
    end
end
println("\nBY DEFINITION, ", sum(length(what) for (_, what) in lost; init = 0), " calls"); for (k, n) in sort(collect(by); by = last, rev = true); println(lpad(n, 6), "  ", label(exprs[k])); end
println("\nWHERE"); for (mi, what) in lost, (i, c, x, y) in what; println("  ", owner(mi.def.module), "  ", first(string(mi.def.name, " ", mi.specTypes), 150), "\n      ", first(string(c), 110), "  ", first(string(x), 80), "  ->  ", first(string(y), 80)); end
