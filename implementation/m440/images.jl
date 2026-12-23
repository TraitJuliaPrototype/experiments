# m440 (E-858): the types and the code in package images, the membership in the session, in a package loaded after or before
# them, or in one the image was written with.      images.jl <session|after|before|written|both>
using TraitWorld, NTypes
const K = ARGS[1]; K == "before" && using NMem
K == "written" || (using NUse); K in ("written", "both") && using NUseMem
const U = K == "written" ? NUseMem : NUse; const FS = (U.make, U.tree, U.vec, U.dyn, U.isnode); const GOOD = "1 1 17 1 false"; const BAD = join(fill("raises", 5), " ")
bad = 0; row(n, v, want) = (global bad; v == want || (bad += 1); println(rpad(K, 9), rpad(n, 22), rpad(v, 44), v == want ? "right" : "WRONG"); flush(stdout))
t(f) = try string(Base.invokelatest(f)) catch e; e isa TypeError ? "raises" : string(typeof(e)) end
calls() = join([t(() -> f(HT(1))) for f in FS], " ")
new() = t(() -> Core.eval(Main, :(NTypes.Node{HT}(Fi{HT}(HT(2))).v.x.x)))
shapes(M) = string(M.shape(M.HELD) == ((Fi{HT},), sizeof(Tw), isbitstype(Tw), Base.elsize(Vector{Tw})), " ", M.HELD === NTypes.held(Node), " ", M.HELD === NTypes.Node{HT})
if K in ("session", "after")
    row("none", calls(), BAD); row("none, new", new(), "raises"); w0 = Base.get_world_counter()
    K == "session" ? Core.eval(Main, :(@implement Q HT)) : Core.eval(Main, :(using NMem))
    row("old world", join([t(() -> Base.invoke_in_world(w0, f, HT(1))) for f in FS], " "), BAD)
end
row("member", calls(), GOOD); row("member, new", new(), "2"); row("the type", Base.invokelatest(shapes, U), "true true true")
K == "both" && row("one type", string(NUse.HELD === NUseMem.HELD, " ", NUse.HELDTREE === NUseMem.HELDTREE, " ", Base.invokelatest(NUse.make, HT(3)), " ", NUseMem.make(HT(3))), "true true 3 3")
K in ("written", "both") && row("value in the image", string(NUseMem.V.v.x.x, " ", NUseMem.V isa NTypes.Node), "7 true")
Base.invokelatest(delete_membership, Q, HT); row("ended", calls(), BAD); row("ended, new", new(), "raises")
Core.eval(Main, :(@implement Q HT)); row("again", calls(), GOOD); row("again, new", new(), "2")
exit(bad == 0 ? 0 : 1)
