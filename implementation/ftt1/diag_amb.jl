using TraitWorld, Test
amb = Test.detect_ambiguities(TraitWorld; recursive = true)
for (a, b) in amb
    a.name === :Dynamic || b.name === :Dynamic || continue
    println(a, "\n  ", b)
end
