struct Aa; x::Any; end
f1(x) = x + 1
function g(v, n); s = 0; for i in 1:n; s = f1(Base.inferencebarrier(s)); end; s; end
g(1, 10); n = parse(Int, ARGS[1]); g(1, n)
