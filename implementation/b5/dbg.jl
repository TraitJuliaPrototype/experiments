include("onepass.jl"); include("prog/callback.jl")
p,q = compare("made", Tuple{typeof(made),Float64})
for (s,a) in q.answers; println(a, " ", sh(s.mi,200), " ", call_of(s)); display(s.src); end
for (P,f) in q.owner.tables.flows; println(sh(P isa CC.ClosedSite ? (P.key,P.k) : P,150), " <- ", [sh(x isa CC.ClosedSite ? (x.key,x.k) : x,120) for x in f]); end
for t in q.owner.tables.used_types; println(t, " at ", [sh(x isa CC.ClosedSite ? (x.key,x.k) : x,120) for x in q.owner.tables.used_at[t]]); end
