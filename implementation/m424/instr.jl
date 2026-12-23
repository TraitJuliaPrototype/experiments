# m424 (E-794): n applications made at run time.   instr.jl <Vector|Pl|Dict> <n>
const SINK, HEAD, P, R = Ref{Any}(), Ref{Any}(), Ref{Any}(), Ref{Any}()
struct Pl{T<:Real} end
one(n, F, p) = (HEAD[] = F; P[] = p; for _ in 1:n; SINK[] = HEAD[]{P[]}; end)
two(n, F, p, q) = (HEAD[] = F; P[] = p; R[] = q; for _ in 1:n; SINK[] = HEAD[]{P[],R[]}; end)
n = parse(Int, ARGS[2]); k = ARGS[1]
k == "Vector" ? one(n, Vector, Int) : k == "Pl" ? one(n, Pl, Int) : two(n, Dict, Int, String)
