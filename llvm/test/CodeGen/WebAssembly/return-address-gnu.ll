; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -asm-verbose=false -wasm-keep-registers | FileCheck %s

; Nobody knows a return address.  On a GNU system that is no error, since many
; programs ask for one that can do without: the answer is 0.

; CHECK-LABEL: test_returnaddress:
; CHECK: i64.const $push[[#R:]]=, 0
; CHECK-NEXT: end_function
define ptr @test_returnaddress() {
  %r = call ptr @llvm.returnaddress(i32 0)
  ret ptr %r
}

declare ptr @llvm.returnaddress(i32 immarg)
