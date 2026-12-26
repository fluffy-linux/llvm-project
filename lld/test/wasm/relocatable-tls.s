# RUN: llvm-mc -filetype=obj -triple=wasm64-unknown-unknown -o %t.o %s
# RUN: wasm-ld -m wasm64 -r -o %t.wasm %t.o
# RUN: obj2yaml %t.wasm | FileCheck %s

# With -r an undefined thread-local variable stays undefined, as every other
# symbol does.

.globaltype __tls_base, i64

.globl address
address:
  .functype address () -> (i64)
  global.get __tls_base
  i64.const elsewhere@TLSREL
  i64.add
  end_function

.type elsewhere,@object
.section .tdata.elsewhere,"T",@
.size elsewhere, 4

.section  .custom_section.target_features,"",@
  .int8 2
  .int8 43
  .int8 7
  .ascii  "atomics"
  .int8 43
  .int8 11
  .ascii  "bulk-memory"

# CHECK: Type:            R_WASM_MEMORY_ADDR_TLS_SLEB64
# CHECK: Name:            elsewhere
# CHECK-NEXT: Flags:           [ UNDEFINED
