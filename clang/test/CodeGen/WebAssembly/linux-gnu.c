// RUN: %clang_cc1 -triple wasm64-unknown-linux-gnu -exception-model=wasm -mllvm -wasm-enable-eh -target-feature +exception-handling -fexceptions -emit-llvm -o - %s | FileCheck %s
// RUN: %clang_cc1 -triple wasm64-unknown-linux-gnu -E -dM %s | FileCheck --check-prefix=MACROS %s

// WebAssembly as one more machine of Linux.

// MACROS-DAG: #define __linux__ 1
// MACROS-DAG: #define __gnu_linux__ 1
// MACROS-DAG: #define __unix__ 1
// MACROS-DAG: #define __wasm64__ 1
// MACROS-DAG: #define __INT64_TYPE__ long int
// MACROS-DAG: #define __INTMAX_TYPE__ long int
// MACROS-DAG: #define __WINT_TYPE__ unsigned int
// MACROS-DAG: #define __SIZEOF_LONG_DOUBLE__ 16

// Each argument takes 8 bytes or more.
int next(__builtin_va_list ap) { return __builtin_va_arg(ap, int); }
// CHECK-LABEL: define {{.*}}i32 @next(
// CHECK: %argp.next = getelementptr inbounds i8, ptr %argp.cur, i64 8

// A cleanup in C needs a personality that the back end knows.
void done(int *);
void work(void);
void cleans(void) { __attribute__((cleanup(done))) int i = 0; work(); }
// CHECK: define {{.*}}void @cleans() {{.*}}personality ptr @__gxx_wasm_personality_v0
// CHECK: cleanuppad within none

// main keeps its name.
int main(int argc, char **argv) { return 0; }
// CHECK: define {{.*}}i32 @main(
// CHECK-NOT: __main_argc_argv
