for i in 1:1; push!(LOG, run1(nspf, 0x03)); end             # FW{UInt8}, in an included file
let s = 0; for i in 1:2; s += i; end; push!(LOG, run1(nspf, 'c') * " s=$s"); end
