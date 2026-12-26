; RUN: llc < %s -asm-verbose=false | FileCheck %s

; The C23 functions for the minimum and the maximum of two long doubles.

target triple = "wasm64-unknown-linux-gnu"

; CHECK-LABEL: minimum:
; CHECK: call fminimuml
define fp128 @minimum(fp128 %x, fp128 %y) {
  %r = call fp128 @llvm.minimum.f128(fp128 %x, fp128 %y)
  ret fp128 %r
}
; CHECK-LABEL: maximum:
; CHECK: call fmaximuml
define fp128 @maximum(fp128 %x, fp128 %y) {
  %r = call fp128 @llvm.maximum.f128(fp128 %x, fp128 %y)
  ret fp128 %r
}
; CHECK-LABEL: minimum_number:
; CHECK: call fminimum_numl
define fp128 @minimum_number(fp128 %x, fp128 %y) {
  %r = call fp128 @llvm.minimumnum.f128(fp128 %x, fp128 %y)
  ret fp128 %r
}
; CHECK-LABEL: maximum_number:
; CHECK: call fmaximum_numl
define fp128 @maximum_number(fp128 %x, fp128 %y) {
  %r = call fp128 @llvm.maximumnum.f128(fp128 %x, fp128 %y)
  ret fp128 %r
}
