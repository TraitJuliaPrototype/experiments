module FOwnP; using TraitWorld, FTypes; @trait P9{E<:R}; @implement P9{T} Bx{T} where {T}; @implement R Bx{T} where {T<:R}; @implement Q P9; end
