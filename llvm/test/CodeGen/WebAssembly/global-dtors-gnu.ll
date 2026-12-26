; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -asm-verbose=false | FileCheck %s
; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -filetype=obj -o - | obj2yaml | FileCheck %s --check-prefix=OBJ

; On a GNU system destructors are in .fini_array, as with ELF: the dynamic linker
; calls them.

declare void @destructor()
declare void @early_destructor()

@llvm.global_dtors = appending global [2 x { i32, ptr, ptr }] [
  { i32, ptr, ptr } { i32 65535, ptr @destructor, ptr null },
  { i32, ptr, ptr } { i32 200, ptr @early_destructor, ptr null }
]

; CHECK: .section .fini_array.200,"",@
; CHECK-NEXT: .p2align 3
; CHECK-NEXT: .int64 early_destructor
; CHECK: .section .fini_array,"",@
; CHECK-NEXT: .p2align 3
; CHECK-NEXT: .int64 destructor
; CHECK-NOT: __cxa_atexit

; OBJ: Type:            DATA
; OBJ: Type:            R_WASM_TABLE_INDEX_I64
; OBJ: SegmentInfo:
; OBJ: Name:            .fini_array.200
; OBJ: Name:            .fini_array
