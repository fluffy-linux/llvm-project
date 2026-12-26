// WebAssembly as one more machine of Linux: the linker is called as GNU's is, and
// code can always be moved.

// RUN: %clang -### --target=wasm64-unknown-linux-gnu --sysroot=%S/Inputs/wasm64_linux_gnu_tree %s 2>&1 | FileCheck %s
// CHECK: "-cc1" "-triple" "wasm64-unknown-linux-gnu"
// CHECK-SAME: "-mrelocation-model" "pic" "-pic-level" "2" "-pic-is-pie"
// CHECK-SAME: "-fmath-errno"
// CHECK-SAME: "-target-feature" "+atomics" "-target-feature" "+exception-handling" "-target-feature" "+simd128" "-target-feature" "-bulk-memory-opt" "-mllvm" "-wasm-enable-eh" "-mllvm" "-wasm-enable-sjlj" "-mllvm" "-wasm-use-legacy-eh=false"
// CHECK-NOT: "-fvisibility=hidden"
// CHECK-SAME: "-exception-model=wasm"
// CHECK: "{{.*}}ld{{(.exe)?}}"
// CHECK-SAME: "-m" "wasm64" "-pie" "-dynamic-linker" "{{.*}}/ld-linux-wasm64.so.1"
// CHECK-SAME: "{{.*}}Scrt1.o"
// CHECK-SAME: "-lc"

// RUN: %clang -### --target=wasm64-unknown-linux-gnu -fno-pic -no-pie -c %s 2>&1 | FileCheck --check-prefix=NOPIC %s
// NOPIC: "-mrelocation-model" "pic"

// RUN: %clang -### --target=wasm64-unknown-linux-gnu -shared -fPIC -fsemantic-interposition %s 2>&1 | FileCheck --check-prefix=SHARED %s
// SHARED: "-fsemantic-interposition"
// SHARED: "-shared"
// SHARED-NOT: "-dynamic-linker"

// RUN: %clangxx -### --target=wasm64-unknown-linux-gnu %s 2>&1 | FileCheck --check-prefix=CXX %s
// CXX: "-lc++" "-lm"
// CXX: "{{.*}}libclang_rt.builtins{{.*}}.a"
