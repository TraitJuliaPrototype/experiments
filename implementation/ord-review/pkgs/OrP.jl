module OrP # plain
@noinline call(f, x, n) = f(x, n); inl(f, x, n) = f(x, n); leaf(x) = 1; const BOX = Ref{Any}(1)
@eval bnd(f, x, n) = ($(Expr(:meta, :facts_boundary)); leaf(BOX[]) + f(x, n))
end
