# library.jl <out>: `make_library(…; bundle = true)`, a function that uses a library of a JLL package, for library.sh
using TraitWorld, Libiconv_jll
iconv_version(k::Cint)::Cint = unsafe_load(cglobal((:_libiconv_version, libiconv), Cint)) * k
make_library([iconv_version => (Cint, (Cint,))], ARGS[1]; bundle = true)
