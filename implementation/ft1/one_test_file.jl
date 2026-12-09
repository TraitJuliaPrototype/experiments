# Run one of the library's test files as runtests.jl runs it: in a module of its own.   julia --project=<lib> one_test_file.jl <lib>/test/<file>
Base.include(Module(:T), abspath(ARGS[1]))
