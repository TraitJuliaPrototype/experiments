# ne8b: the review's cases (from ../ne8b-review on `ne8-review`), included by probe.jl; mkpkgs-review.py writes their packages
TAGS = "@eval RDep const TAG = \"s\""; TAG1 = "@eval RDep const TAG = 1"
HX = "@eval Main using RPl: HT; " * IMP("HT")
UNM = "TraitWorld.delete_membership(Base.Equatable, HT; by = RAdd)"
UNC(R) = "TraitWorld.delete_membership(Base.Equatable, HT; by = $R)"
own(P) = [Symbol(P)]
c("dcentry", "VDcE, RPl", own("VDcE"), IMP("HT"), "VDcE, RPl", "d(x::HT)::Int = x.x > 9 ? dec(x) : 1")
c("dcentrypkg", "RPl, VDcE, RAdd", own("VDcE"), "", "VDcE, RPl", "d(x::HT)::Int = x.x > 9 ? dec(x) : 1")
c("dccall", "VDdu, VDd, RPl", [:VDd, :VDdu], IMP("HT"), "VDdu, RPl", EH)
c("dccall2", "VDdv, VDd, RPl", [:VDd, :VDdv], IMP("HT"), "VDdv, RPl", EH)
c("optwo", "VOpT, ROpD, RPl", [:ROpD, :VOpT], IMP("HT"), "VOpT, ROpD, RPl", "d(x::Sq, h::HT)::Int = e(x, h)")
for P in ("VTi", "VTj", "VPj", "VTe", "VTg", "VTt", "VTv", "VTw", "VTx", "VTy", "VTz", "VMs", "VAp", "VAs", "VAt", "VGm")
    c(P, "$P, RPl", own(P), IMP("HT"), "$P, RPl", EH)
    c(P * "pkg", "RPl, $P, RAdd", own(P), "", "$P, RPl", EH)
    c("none-$P", "$P, RPl", own(P), ["", ""], "$P, RPl", EH)
end
c("VUn", "VUn, RPl", own("VUn"), IMP("HT"), "VUn, RPl", "d(x::HT)::Int = x.x > 9 ? e(x) : 1")
for P in ("VCpa", "VCpb"); c(P, "RDep, $P", [:RDep, Symbol(P)], TAGS, P, E); c("none-$P", "RDep, $P", [:RDep, Symbol(P)], ["", ""], P, E); end
c("VCpc", "VCpc", own("VCpc"), "Base.delete_method(only(methods(VCpc.later)))", "VCpc", E)
c("candlow", "VCa", own("VCa"), "VCa.low(a::W1) = \"s\"", "VCa", E)
c("candnew", "VCa", own("VCa"), "struct W2; x::Int; end; VCa.wid(a::W2)::String = \"s\"; @implement Wd W2", "VCa", E)
c("candraise", "VCa", own("VCa"), "VCa.low(a::W1) = error(\"x\")", "VCa", E)
c("sigadd", "VSg, VSd", [:VSd, :VSg], "@implement Pl P1", "VSg, VSd", "d(a::P1, x::Int)::Int = x > 9 ? VSd.pput(a, x) : 1")
c("sigdel", "VSh, VSd", [:VSd, :VSh], "TraitWorld.delete_membership(Pl, P1; by = VSh)", "VSh, VSd", "d(a::P1, x::Int)::Int = x > 9 ? VSd.pput(a, x) : 1")
c("none-VSh", "VSh, VSd", [:VSd, :VSh], ["", ""], "VSh, VSd", "d(a::P1, x::Int)::Int = x > 9 ? VSd.pput(a, x) : 1")
for P in ("VGa", "VGb"); c(P, P, own(P), "$P.TBL[] = \"s\"", P, E); c("none-$P", P, own(P), ["", ""], P, E); end
for P in ("VAa", "VAb", "VAc"); c(P, "VPa, $P", own(P), "VPa.TBL[] = \"s\"", P, E); c("none-$P", "VPa, $P", own(P), ["", ""], P, E); end
c("VAd", "VAd", own("VAd"), "VAd.TBL[] = \"s\"", "VAd", E); c("none-VAd", "VAd", own("VAd"), ["", ""], "VAd", E)
for P in ("VLi", "VLj"); c(P, "RDep, $P", [:RDep, Symbol(P)], TAGS, P, E); c("none-$P", "RDep, $P", [:RDep, Symbol(P)], ["", ""], P, E); end
c("limlater", "RDep, VLj", [:RDep, :VLj], "VLj.later(x::VLj.Wp{Int}) = \"s\"", "VLj", E)
c("mutin", "VMu", own("VMu"), "@eval VMu const I1 = Im(Mc(\"s\", 1))", "VMu", E)
c("mutsame", "VMu", own("VMu"), "@eval VMu const I1 = Im(Mc(1, 1))", "VMu", E)
c("mutclos", "VMu", own("VMu"), "@eval VMu const F1 = x -> \"s\"", "VMu", "d(x::Int)::Int = e2(x)")
c("mutsvec", "VMu", own("VMu"), "@eval VMu const SV = Core.svec(\"s\", 2)", "VMu", "d(x::Int)::Int = e3(x)")
c("eff", "VEf", own("VEf"), "VEf.own(x::Int) = x > 100 ? error(\"x\") : 1", "VEf", E); c("none-VEf", "VEf", own("VEf"), ["", ""], "VEf", E)
c("exctnew", "VEx", own("VEx"), "VEx.own(x::Int) = x > 100 ? throw(ErrorException(\"x\")) : x", "VEx", E)
c("exctother", "VEy", own("VEy"), "VEy.own(x::Int) = x > 100 ? throw(ErrorException(\"x\")) : x", "VEy", E)
c("obllow", "RDep, VPu", [:RDep, :VPu], "@eval RDep low(x) = \"s\"", "VPu", E)
c("shadow", "VSn", own("VSn"), "@eval VSn one(x) = \"s\"", "VSn", E)
c("shadowexp", "VSn", own("VSn"), "@eval VSn.Q (one(x) = \"s\"; export one)", "VSn", E)
c("convert", "VCv, RPl", own("VCv"), "Base.delete_method(which(convert, Tuple{Type{HT}, Int}))", "VCv", E)
c("kwbody", "VKw", own("VKw"), "@eval VKw kf(x; k = 1) = \"s\"", "VKw", E)
c("callable", "VCb", own("VCb"), "(f::VCb.Fn)(y::Int) = \"s\"", "VCb", E)
c("ctor", "VTf", own("VTf"), "VTf.Tf(x::Int) = VTf.Tf{String}(\"s\")", "VTf", E)
for (P, b) in ("VBx" => "d(x::HT)::Int = 1", "VBy" => "d(x::HT)::Int = 1", "VBz" => "d(x::Int, y::HT)::Int = e(x, y)"); c(P, "$P, RPl", own(P), IMP("HT"), "$P, RPl", b); end
# sequences: refused, repaired, broken again; a repaired middle; a constant redefined to one read alike, then to another
c("seqsame", "RDep, RCt", [:RDep, :RCt], [TAG1, TAG1], "RCt", E)
c("seqsamebad", "RDep, RCt", [:RDep, :RCt], [TAG1, TAGS], "RCt", E)
c("seqrepair", "RDep, RCt", [:RDep, :RCt], [TAGS, TAG1], "RCt", E)
c("seqrepairbad", "RDep, RCt", [:RDep, :RCt], [TAGS, TAG1, TAGS], "RCt", E)
c("seqtwo", "RDep, RCt", [:RDep, :RCt], [TAGS, "@eval RDep const TAG = 2", "@eval RDep const TAG = 2.0"], "RCt", E)
c("seqchain", "RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], ["@eval RDep low(x::Int) = \"s\"", "Base.delete_method(which(RDep.low, Tuple{Int}))"], "RC3", E)
c("seqchainbad", "RDep, RC2b, RC3", [:RDep, :RC2b, :RC3], ["@eval RDep low(x::Int) = \"s\"", "Base.delete_method(which(RDep.low, Tuple{Int}))", "@eval RDep low(x::Int) = 2.0"], "RC3", E)
c("seqmem", "RIsa, RPl, RAdd", own("RIsa"), ["", UNM], "RIsa, RPl", EH)
c("seqmemback", "RIsa, RPl", own("RIsa"), [IMP("HT"), "TraitWorld.delete_membership(Base.Equatable, HT; by = Main)", IMP("HT")], "RIsa, RPl", EH)
# --- second round
for P in ("VRi", "VRj", "VRt", "VRv", "VRw", "VRx", "VRy", "VRg", "VRp", "VRa", "VRn", "VRh", "VRf", "VRm")
    c(P, "$P, RPl, RAdd", own(P), UNM, "$P, RPl", EH); c("none-$P", "$P, RPl, RAdd", own(P), ["", ""], "$P, RPl", EH)
end
for P in ("VNn", "VNt", "VNc"); c(P, "$P, RPl", own(P), IMP("HT"), "$P, RPl", EH); c(P * "pkg", "$P, RPl, RAdd", own(P), "", "$P, RPl", EH); end
c("dcotherpkg", "RPl, VDcF, RAdd", own("VDcF"), "", "VDcF, RPl", "d(x::Int)::Int = okk(x)")
c("dcopenpkg", "RPl, VDcF, RAdd", own("VDcF"), "", "VDcF, RPl", "function d(x::T)::Int where {T <: Base.Equatable}\n return dec(x)\nend")
c("dcchainpkg", "RPl, VDcF, VDcG, RAdd", [:VDcF, :VDcG], "", "VDcG, RPl", "d(x::HT)::Int = dg(x)")
c("dcchainfirst", "RPl, RAdd, VDcF, VDcG", [:VDcF, :VDcG], "", "VDcG, RPl", "d(x::HT)::Int = dg(x)")
c("none-VDcF", "RPl, VDcF", own("VDcF"), ["", ""], "VDcF, RPl", "d(x::Int)::Int = okk(x)")
c("opendecl", "VOd", own("VOd"), "@eval VOd @declare h(x)::Union{Int,String}", "VOd", E)
c("opendecldep", "VDe, VOe", [:VDe, :VOe], "@eval VDe @declare undt(x)::Union{Int,String}", "VOe", E)
c("owndecl", "VOf", own("VOf"), "@eval VOf @declare h(x)::Union{Int,String}", "VOf", E)
c("callarg", "VCl, RPl, RAdd", own("VCl"), UNM, "VCl, RPl", "d(x::HT)::Int = 1"); c("none-VCl", "VCl, RPl, RAdd", own("VCl"), ["", ""], "VCl, RPl", "d(x::HT)::Int = 1")
c("VGc", "VGc", own("VGc"), "VGc.TBL[] = \"s\"", "VGc", E); c("VGe", "VGd, VGe", own("VGe"), "VGd.TBL[] = \"s\"", "VGe", E); c("none-VGe", "VGd, VGe", own("VGe"), ["", ""], "VGe", E)
# --- third round
c("ownopen", "VOw, RPl", own("VOw"), IMP("HT"), "VOw, RPl", "d(x::Int, y::HT)::Int = x > 9 ? e(x, y) : 1")
c("ownopenpkg", "VOw, RPl, RAdd", own("VOw"), "", "VOw, RPl", "d(x::Int, y::HT)::Int = x > 9 ? e(x, y) : 1")
c("dccall4pkg", "VDl, VDk, RPl, RAdd", [:VDk, :VDl], "", "VDl, RPl", "d(x::HT)::String = x.x > 9 ? e(x) : \"a\"")
c("VAq", "VAq, RPl", own("VAq"), IMP("HT"), "VAq, RPl", EH); c("VAr", "VAr, RPl", own("VAr"), IMP("HT"), "VAr, RPl", EH)
# (these have no answer: the package is refused at its own check, or the change is refused, so the case asks nothing)
for n in split("VAs VAspkg VGb VGe VMs VMspkg VNn VNnpkg VPj VPjpkg VRa VRg VRh VRi VRj VTe VTepkg VTi VTipkg VTj VTjpkg VTt VTtpkg VTv VTvpkg " *
               "VTw VTwpkg VTx VTxpkg VTy VTypkg VUn convert eff kwbody none-VAs none-VEf none-VGb none-VGe none-VMs none-VPj none-VRa none-VRg " *
               "none-VRh none-VRi none-VRj none-VSh none-VTe none-VTi none-VTj none-VTt none-VTv none-VTw none-VTx none-VTy sigdel")
    delete!(C, n)
end
# --- ne8b: one kind of question decides alone (mutants.sh)
c("meet", "WMt, RPl", own("WMt"), IMP("HT"), "WMt, RPl", "d(x::Int)::Int = (WMt.e(mk(x)); 1)"); c("none-WMt", "WMt, RPl", own("WMt"), ["", ""], "WMt, RPl", "d(x::Int)::Int = (WMt.e(mk(x)); 1)")
c("passed", "WPa, WPb, WPc", [:WPa, :WPb, :WPc], "@eval WPa hh(x::Int) = \"s\"", "WPc", E); c("none-WPc", "WPa, WPb, WPc", [:WPa, :WPb, :WPc], ["", ""], "WPc", E)
