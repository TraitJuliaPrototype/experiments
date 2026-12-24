# The library without the change of 754 (a control): <tree>/src/trait.jl and standin.jl in place, bounds.jl as it is.
import sys
for f, a, b in (("trait.jl", "if attype && rt !== :Self && _mentions(rt, :Self) && !_mentions_below(rt)", "if false"),
                ("standin.jl", "return CC.same_type_set(X) || _at_type_trait(X)", "return CC.same_type_set(X)")):
    p = sys.argv[1] + "/src/" + f; s = open(p).read(); assert s.count(a) == 1, (f, s.count(a)); open(p, "w").write(s.replace(a, b))
