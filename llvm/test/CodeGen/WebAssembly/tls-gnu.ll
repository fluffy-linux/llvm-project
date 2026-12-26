; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -mattr=+bulk-memory,+atomics -relocation-model=pic -asm-verbose=false -disable-wasm-fallthrough-return-opt -wasm-disable-explicit-locals | FileCheck %s

; On a GNU system a thread-local variable can be another shared object's: its
; address comes from the GOT.  There is no model in which it is known earlier.

@external = external thread_local global i32
@early = external thread_local(initialexec) global i32
@hidden = external hidden thread_local global i32
@own = internal thread_local global i32 1

; CHECK-LABEL: address_of_external:
; CHECK: global.get external@GOT@TLS
define ptr @address_of_external() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @external)
  ret ptr %p
}
; CHECK-LABEL: address_of_early:
; CHECK: global.get early@GOT@TLS
define ptr @address_of_early() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @early)
  ret ptr %p
}
; CHECK-LABEL: address_of_hidden:
; CHECK-DAG: global.get __tls_base
; CHECK-DAG: i64.const hidden@TLSREL
define ptr @address_of_hidden() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @hidden)
  ret ptr %p
}
; CHECK-LABEL: address_of_own:
; CHECK-DAG: global.get __tls_base
; CHECK-DAG: i64.const own@TLSREL
define ptr @address_of_own() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @own)
  ret ptr %p
}
