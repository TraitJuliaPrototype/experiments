# ne8: a method of Julia's internal function below `isperm`: what KP's `perm` rests on in Julia's own code (a pirate's).
module KSum
Base._isperm(v::Vector{Int}) = "a permutation"
end
