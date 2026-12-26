# RUN: llvm-mc -triple=wasm64-unknown-linux-gnu -filetype=obj -o %t.o %s
# RUN: obj2yaml %t.o | FileCheck %s
# RUN: not llvm-mc -triple=wasm64-unknown-linux-gnu -filetype=obj -o /dev/null --defsym ERR=1 %s 2>&1 | FileCheck --check-prefix=ERR %s

# A symbol with a version is an alias with the version in its name, where linkers
# for ELF look for it.  It may stand before the symbol's definition.

.symver old, api@V1
.symver new, api@@V2
.symver only, other@@@V1
.symver data, data@V1

.globl old
old:
  .functype old (i32) -> (i64)
  i64.const 1
  end_function

.weak new
new:
  .functype new (i32) -> (i64)
  i64.const 2
  end_function

.globl only
only:
  .functype only () -> ()
  end_function

.section .data.data,"",@
.globl data
data:
  .int32 3
  .size data, 4

.ifdef ERR
.functype nowhere () -> ()
.symver nowhere, nowhere@V1
.symver old, nothing
.endif

# CHECK-DAG: Name:            'api@V1'{{[[:space:]]+}}Flags:           [  ]{{[[:space:]]+}}Function:        0
# CHECK-DAG: Name:            'api@@V2'{{[[:space:]]+}}Flags:           [ BINDING_WEAK ]{{[[:space:]]+}}Function:        1
# CHECK-DAG: Name:            'other@@V1'{{[[:space:]]+}}Flags:           [  ]{{[[:space:]]+}}Function:        2
# CHECK-DAG: Name:            'data@V1'{{[[:space:]]+}}Flags:           [  ]{{[[:space:]]+}}Segment:         0{{[[:space:]]+}}Size:            4

# ERR-DAG: error: expected a '@' in the name
