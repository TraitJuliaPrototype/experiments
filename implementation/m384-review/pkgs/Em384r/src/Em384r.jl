# On top of both.
module Em384r
using Cm384r, Dm384r; const C = Cm384r
struct Q end
for k in 1:C.NF; f = getfield(C, Symbol(:f, k)); C.inst(f, Union{Q,Dm384r.B{k}}); C.inst(f, Q); end
C.inst(Dm384r.own, Q); C.inst(Dm384r.own, Union{Q,Int}); C.inst(Dm384r.own, C.S)
end
