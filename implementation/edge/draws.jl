# draws.jl: what genimg.jl draws for a seed, in its order: the methods, memberships and later events (`draw`), and the callers alone (`draws`)
function draw(g, nc, ne)
    heads = Set{String}(); fresh(m) = (h = replace(head(m), r"\b[wy]::" => "::", r"\by\b" => "::Any"); h in heads ? false : (push!(heads, h); true))
    ms = filter(fresh, general(g)); append!(ms, filter(fresh, [newmethod(g) for _ in 1:pick(g, 0:3)]))
    mems = ["Grow $(fam(f))" for f in FAMS]; append!(mems, unique([pick(g, MEMS) for _ in 1:pick(g, 0:2)]))
    later = String[]
    while length(later) < ne
        if chance(g, 0.65); m = newmethod(g); fresh(m) && push!(later, m)
        else; m = pick(g, MEMS); s = "@implement $m"; (m in mems || s in later) || push!(later, s); end
    end
    (; ms, mems, later, cs = [[caller(g) for _ in 1:nc] for _ in 1:3])
end
draws(g, nc, ne) = draw(g, nc, ne).cs
