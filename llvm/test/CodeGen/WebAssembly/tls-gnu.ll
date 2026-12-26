; RUN: llc < %s -mtriple=wasm64-unknown-linux-gnu -mattr=+bulk-memory,+atomics -relocation-model=pic -asm-verbose=false -disable-wasm-fallthrough-return-opt -wasm-disable-explicit-locals | FileCheck %s

; On a GNU system a thread-local variable can be another shared object's: its
; address comes from the GOT.  In the initial-exec model, the file's own have a
; fixed distance from the thread pointer.

@external = external thread_local global i32
@early = external thread_local(initialexec) global i32
@hidden = external hidden thread_local global i32
@own = internal thread_local global i32 1
@hidden_early = external hidden thread_local(initialexec) global i32
@own_early = internal thread_local(initialexec) global i32 1
@own_exec = internal thread_local(localexec) global i32 1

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
; CHECK-LABEL: address_of_hidden_early:
; CHECK-DAG: global.get __tls_static_base
; CHECK-DAG: i64.const hidden_early@TLSREL
define ptr @address_of_hidden_early() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @hidden_early)
  ret ptr %p
}
; CHECK-LABEL: address_of_own_early:
; CHECK-DAG: global.get __tls_static_base
; CHECK-DAG: i64.const own_early@TLSREL
define ptr @address_of_own_early() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @own_early)
  ret ptr %p
}
; CHECK-LABEL: address_of_own_exec:
; CHECK-DAG: global.get __tls_static_base
; CHECK-DAG: i64.const own_exec@TLSREL
define ptr @address_of_own_exec() {
  %p = call ptr @llvm.threadlocal.address.p0(ptr @own_exec)
  ret ptr %p
}
