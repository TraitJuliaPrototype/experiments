module FOwnE; using TraitWorld, FTypes; @trait R9; @trait P9{E<:R9}; @implement P9{T} Bx{T} where {T}; @implement R9 P9; @implement Q P9; @implement R9 HT; end
