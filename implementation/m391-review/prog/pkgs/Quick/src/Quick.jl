module Quick
f(x) = x + 1
g(x) = string(f(x), "!")
precompile(g, (Int,))
end
