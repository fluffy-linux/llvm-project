# RUN: llvm-mc -filetype=obj -triple=wasm64-unknown-unknown -o %t.o %s
# RUN: wasm-ld -m wasm64 -r -o %t.wasm %t.o
# RUN: obj2yaml %t.wasm | FileCheck %s
# RUN: not wasm-ld -m wasm64 --no-entry --export=__wasm_call_ctors -o %t.exe %t.o 2>&1 | FileCheck --check-prefix=ERR %s

# glibc calls constructors with the arguments of main.  wasm-ld can't do that, but
# with -r it has only to pass them on.

constructor:
  .functype constructor (i32, i64, i64) -> ()
  end_function

.section .init_array,"",@
.p2align 3
.int64 constructor

# CHECK: InitFunctions:
# CHECK-NEXT: - Priority: 65535
# ERR: error: constructor functions cannot take arguments: constructor
