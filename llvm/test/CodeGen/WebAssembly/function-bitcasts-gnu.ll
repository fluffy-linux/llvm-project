; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -asm-verbose=false -disable-wasm-fallthrough-return-opt -wasm-keep-registers | FileCheck %s
; RUN: llc < %s -mtriple=wasm64-unknown-unknown -asm-verbose=false -disable-wasm-fallthrough-return-opt -wasm-keep-registers | FileCheck %s --check-prefix=UNKNOWN

; A C program without a prototype, or with a wrong one, passes an int where the
; callee reads a long or a pointer, or the other way round.  On a GNU system that
; works as on its other machines, where both are registers.

declare i64 @takes_long(i64)
declare i32 @takes_int(i32)

; CHECK-LABEL: int_for_long:
; CHECK: call $push[[#]]=, .Ltakes_long_bitcast
; UNKNOWN-LABEL: int_for_long:
; UNKNOWN: call $push[[#]]=, .Ltakes_long_bitcast_invalid
define i32 @int_for_long(i32 %a) {
  %r = call i32 @takes_long(i32 %a)
  ret i32 %r
}
; CHECK-LABEL: long_for_int:
; CHECK: call $push[[#]]=, .Ltakes_int_bitcast
define ptr @long_for_int(ptr %a) {
  %r = call ptr @takes_int(ptr %a)
  ret ptr %r
}

; CHECK-LABEL: .Ltakes_long_bitcast:
; CHECK: i64.extend_i32_u
; CHECK: call $push[[#]]=, takes_long
; CHECK: i32.wrap_i64
; CHECK-LABEL: .Ltakes_int_bitcast:
; CHECK: i32.wrap_i64
; CHECK: call $push[[#]]=, takes_int
; CHECK: i64.extend_i32_u
; UNKNOWN-LABEL: .Ltakes_long_bitcast_invalid:
; UNKNOWN: unreachable
