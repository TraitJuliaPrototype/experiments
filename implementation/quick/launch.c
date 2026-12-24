/* launch.c: way B's program. The image of Julia and the packages, then the user's package image, then its `main`:
   everything beside this file (lib/, app/), nothing looked up in a depot */
#include <julia.h>
#include <libgen.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
int main(int argc, char **argv) {
    char exe[PATH_MAX], img[PATH_MAX], cmd[2 * PATH_MAX];
    ssize_t n = readlink("/proc/self/exe", exe, sizeof exe - 1);
    if (n < 0) return 70;
    exe[n] = 0;
    char *dir = dirname(exe);
    snprintf(img, sizeof img, "%s/%s", dir, IMAGE);
    setenv("JULIA_DEPOT_PATH", getenv("LAUNCH_DEPOT") ? getenv("LAUNCH_DEPOT") : dir, 1);   /* the artifacts of the libraries, in artifacts/ */
    jl_options.quiet = 1; jl_options.startupfile = JL_OPTIONS_STARTUPFILE_OFF; jl_options.handle_signals = JL_OPTIONS_HANDLE_SIGNALS_ON;
    jl_init_with_image_file(dir, img);
    snprintf(cmd, sizeof cmd, "Base._require_from_serialized(Base.PkgId(Base.UUID(\"%s\"), \"%s\"), \"%s/%s.ji\", \"%s/%s.so\", \"\")",
             UUID, NAME, dir, "app", dir, "app");
    jl_value_t *m = jl_eval_string(cmd);
    if (jl_exception_occurred()) { jl_call2(jl_get_function(jl_base_module, "showerror"), jl_stderr_obj(), jl_exception_occurred()); return 70; }
    jl_value_t *args = NULL;
    JL_GC_PUSH2(&m, &args);
    jl_value_t *at = jl_apply_array_type((jl_value_t *)jl_string_type, 1);
    args = (jl_value_t *)jl_alloc_array_1d(at, argc - 1);
    for (int i = 1; i < argc; i++) jl_array_ptr_set((jl_array_t *)args, i - 1, jl_cstr_to_string(argv[i]));
    jl_value_t *r = jl_call1(jl_get_function((jl_module_t *)m, "main"), args);
    int code = jl_exception_occurred() ? 1 : r && jl_is_int64(r) ? (int)jl_unbox_int64(r) : 0;
    if (jl_exception_occurred()) { jl_call2(jl_get_function(jl_base_module, "showerror"), jl_stderr_obj(), jl_exception_occurred()); jl_printf(JL_STDERR, "\n"); }
    JL_GC_POP();
    jl_atexit_hook(code);
    return code;
}
