# RUN: split-file %s %t
# RUN: llvm-mc -filetype=obj -triple=wasm64-unknown-unknown -o %t/main.o %t/main.s
# RUN: llvm-mc -filetype=obj -triple=wasm64-unknown-unknown -o %t/member.o %t/member.s
# RUN: rm -f %t/lib.a && llvm-ar rcs %t/lib.a %t/member.o
# RUN: wasm-ld -m wasm64 -r -o %t/out.o %t/main.o %t/lib.a
# RUN: obj2yaml %t/out.o | FileCheck %s

# A weak reference doesn't fetch a member of an archive.  With -r it stays a weak
# reference.

#--- main.s
.functype function () -> ()
.globl use
use:
  .functype use () -> (i64)
  call function
  i64.const data
  end_function
.weak function
.weak data

#--- member.s
.globl function
function:
  .functype function () -> ()
  end_function
.section .data.data,"",@
.globl data
data:
  .int32 1
  .size data, 4

# CHECK-DAG: Name:            function{{[[:space:]]+}}Flags:           [ BINDING_WEAK, UNDEFINED ]
# CHECK-DAG: Name:            data{{[[:space:]]+}}Flags:           [ BINDING_WEAK, UNDEFINED ]
