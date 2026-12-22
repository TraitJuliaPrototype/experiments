# w352-review (E-711): top-level blocks at every shape the re-inference of a block must keep. Each way in a process of its
# own: `blocks1.jl <way>`. The rule (compiler §10.4): FW's ImplementError at each use, whatever compiled it; everything
# else in the block runs once and gives its value. `*c` is the control at the passing member.
const way = ARGS[1]
say(xs...) = println("b1: ", way, ": ", xs...)
if way == "loadblock"             # the block loads the library's package, then uses a member: no hook when it is lowered
    begin
        using RP
        for i in 1:2; end
        say(RP.run1(RP.nspf, 3), " | ", RP.run1(RP.nspf, 3), " | ", RP.run1(RP.nspg, 3))
    end
elseif way == "loadloop"
    for k in 1:2
        m = Base.require(Main, :RP)
        say(Base.invokelatest(getglobal(m, :run1), getglobal(m, :nspf), 3))
        Core.eval(Main, :(begin for i in 1:1; end; say("nested ", $m.run1($m.nspf, 3)); end))
    end
end
if way != "loadblock" && way != "loadloop"
    using RP
    using RP: run0, run1, nspf, nspg, nsp, ub, constg, FW, GW, GV, Grow, gsz, short
end
way in ("loadblock", "loadloop") && exit(0)
cnt = 0; glob = nothing
bump() = (global cnt += 1; cnt)
if way == "effects"               # side effects before the use: once
    for i in 1:3
        bump()
    end
    for i in 1:2
        bump()
        global glob = run1(nspf, 3)
        global cnt2 = (cnt, i)
    end
    say(cnt, " ", cnt2, " ", glob)
elseif way == "nestedeval"
    for i in 1:2
        r = @eval begin
            for j in 1:2; end
            run1(nspf, $i == 1 ? 3 : 'c')
        end
        q = Core.eval(Main, :(let s = 0; for j in 1:3; s += j; end; (s, run0(constg)); end))
        say(r, " | ", q)
    end
elseif way == "ccall"             # a foreigncall and a use; the arguments by name and by a computed expression
    begin
        global x = ccall(:abs, Cint, (Cint,), -5)
        y = @ccall strlen("abcd"::Cstring)::Csize_t
        for i in 1:2; global x += ccall(:abs, Cint, (Cint,), -i); end
        say(x, " ", y, " ", run1(nspf, 3), " | ", run1(ub, 3))
    end
elseif way == "cfunction"
    begin
        p = @cfunction(nspf, Float64, (Int,))
        for i in 1:1; end
        say(run0(() -> ccall(p, Float64, (Int,), 3)))
    end
    for i in 1:2
        q = @cfunction(nspg, Int, (Int,))
        say("GW ", ccall(q, Int, (Int,), 3), " ", run1(nspf, 3))
    end
elseif way == "cfunction2"        # the cfunction's own compile makes the first use, from a compiled function
    ff() = (p = @cfunction(nspf, Int, (Int,)); try ccall(p, Int, (Int,), 3) catch e; short(e) end)
    say(ff(), " | ", ff())
elseif way == "opaque"
    for i in 1:2
        o = Base.Experimental.@opaque (n::Int) -> nsp(FW(n))
        say(run1(o, 3), " | ", run1(o, 3), " ", (Base.Experimental.@opaque (n::Int) -> nsp(GW(n)))(3))
    end
elseif way == "generated"
    @generated function ge(n) ; :(for i in 1:1; end; nsp(FW(n))); end
    @generated function gx(n) ; string(try nsp(FW(1)) catch e; "raised in the generator" end); end
    for i in 1:1; say(run1(ge, 3), " | ", run1(ge, 3), " | ", run1(gx, 3), " | ", run1(gx, 3)); end
elseif way == "trycatch"          # exception handlers, phi nodes, finally, labels in the block itself
    n = 0
    for i in 1:3
        try
            i == 2 && error("two")
            nspf(i)
            global n += 100
        catch e
            global n += e isa ErrorException ? 10 : 1
        finally
            global n += 1000
        end
    end
    say(n)                         # 3000 + 1 + 10 + 1
elseif way == "values"            # literals, quoted expressions, slots, strings, keyword calls and a comprehension
    let a = :(1 + 2), b = (x = 1, y = "s"), acc = Any[]
        for i in 1:3
            isodd(i) && continue
            push!(acc, i, a.args[2], b.y, sort([3, 1, 2]; rev = true), [j^2 for j in 1:i], :(f($i)))
        end
        z = run1(nspf, 3)
        a.args[2] = 7
        say(acc, " ", a, " ", z)
    end
elseif way == "typeddirect"       # the use in the block's own frame, not through a function
    for i in 1:1
        r = try nsp(FW(i)) catch e; short(e) end
        r2 = try gsz(FW(i)) catch e; short(e) end      # the operation itself at the type: its own result, no member used
        say(r, " | ", r2, " | ", nsp(GW(i)))
    end
elseif way == "many"              # a block with twenty members failing, each a type of its own
    for i in 1:1
        rs = String[]
        Base.Cartesian.@nexprs 20 k -> push!(rs, run1(nspf, Val(k)))
        say(length(rs), " ", unique(first.(rs, 26)))
    end
elseif way == "include"
    f = tempname() * ".jl"
    write(f, "for i in 1:1; say(\"inc \", run1(nspf, 3)); end\nmodule IncM; using RP; for i in 1:1; Main.say(\"mod \", RP.run1(RP.nspf, 'c')); end; end\n")
    include(f)
    include_string(Main, "for i in 1:1; say(\"str \", run1(nspf, 0x01)); end")
elseif way == "reflect"           # reflection infers and caches the use with no drain, then the block
    say("inferred ", Base.infer_return_type(constg, ()), " ", Base.infer_effects(ub, (Int,)))
    for i in 1:1; say(run0(constg), " | ", run1(ub, 3), " | ", run1(nspf, 3)); end
elseif way == "gc"                # the copy and the instances under a collection at nearly every allocation's safepoint
    GC.gc(false)
    for k in 1:30
        r = Core.eval(Main, :(let s = 0; for j in 1:3; s += j; end; GC.gc(false); (s, run1(nspf, Val($k)), run1(nspg, Val($k))); end))
        r[1] == 6 && startswith(r[2], "raised Impl") && r[3] == "2" || say("WRONG ", k, " ", r)
    end
    say("done")
elseif way == "defs"              # a block that defines and calls (not inferred), with a ccall (compiled)
    begin
        dd(n) = nsp(FW(n))
        ccall(:abs, Cint, (Cint,), -5)
        for i in 1:1; end
        say(run1(dd, 3), " | ", run1(dd, 3))
    end
elseif way == "rq"                # the package whose body ran blocks while precompiling: twice from its image
    using RQ
    say(RQ.LOG)
    say(run1(nspf, 3), " ", run1(RQ.f8, 0x02), " ", run1(RQ.f8g, 0x02))
    for i in 1:1; say(run1(RQ.f8, 0x02), " ", run1(RQ.f8g, 0x02)); end
end
