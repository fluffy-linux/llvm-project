; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -asm-verbose=false -disable-wasm-fallthrough-return-opt -wasm-disable-explicit-locals -wasm-keep-registers | FileCheck %s

; On a GNU system every variadic argument takes 8 bytes or more, as on its other
; 64-bit machines: a callee that reads a pointer where the caller passes the int
; 0 gets a null pointer.

declare void @callee(i64, ...)

; CHECK-LABEL: three_ints:
; CHECK: i64.const $push[[#OFFSET:]]=, 16
; CHECK: i64.add $push[[#THIRD:]]=, $[[#BUFFER:]], $pop[[#OFFSET]]
; CHECK: i64.extend_i32_u $push[[#C:]]=, $2
; CHECK: i64.store 0($pop[[#THIRD]]), $pop[[#C]]
; CHECK: i64.extend_i32_u $push[[#B:]]=, $1
; CHECK: i64.store 8($[[#BUFFER]]), $pop[[#B]]
; CHECK: i64.extend_i32_u $push[[#A:]]=, $0
; CHECK: i64.store 0($[[#BUFFER]]), $pop[[#A]]
define void @three_ints(i32 %a, i32 %b, i32 %c) {
  call void (i64, ...) @callee(i64 0, i32 %a, i32 %b, i32 %c)
  ret void
}

; CHECK-LABEL: int_and_double:
; CHECK: f64.store 8(
define void @int_and_double(i32 %a, double %b) {
  call void (i64, ...) @callee(i64 0, i32 %a, double %b)
  ret void
}
