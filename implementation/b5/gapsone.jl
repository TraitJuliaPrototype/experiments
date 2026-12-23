# E-922: the passed entries of gaps.jl that do not build today, by the one pass: are their open calls answered by the count?
include("onepass.jl"); include("prog/gaps.jl")
for (f, x) in ((:anyabs, 1), (:sortany, 1), (:eqany, 1), (:hashany, 1), (:joinany, 1), (:dictany, 1), (:caughtshow, "1"), (:files, "x"), (:showself, 1), (:broadcastany, 1), (:runcmd, 1))
    g = getglobal(Gaps, f); compare(string(f), Tuple{typeof(g),typeof(x)}; detail = 8)
end
