# w316-review (E-680): the member hook in a session that loads the library and no trait package, and runs plain code
# that never boxes. Run with JULIA_MEMBER_CHECKS_REPORT=2: each decision on a member that code noted is traced on stderr
# ("member note: ..."), and the checks' counts are printed at exit ("member checks: ..."). On `next` and the fix alike
# the plain workload should note nothing a box's constructor adds.
using TraitWorld
using Dates, LinearAlgebra, Printf
x = rand(60, 60)
y = x * x'
s = sum(sin, 1:1000) + norm(y)
d = Dict(string(i) => i for i in 1:100)
v = sort!(collect(values(d)); rev = true)
t = Date(2026, 12, 20) + Day(3)
str = @sprintf("%.3f %s %d", s, t, v[1])
nt = map(p -> (p.first, p.second^2), collect(d))
r = Ref{Any}(1.5)
z = r[] isa Float64 ? round(Int, r[]) : 0
println("hookcount: done ", length(str), " ", z, " ", length(nt))
