// RUN: %clang_cc1 %s -triple wasm32-unknown-unknown -fexceptions -fcxx-exceptions -exception-model=wasm -mllvm -wasm-enable-eh -target-feature +exception-handling -emit-llvm -o - -std=c++11 | FileCheck %s

// A variable of a thread's that may still have to be initialized is reached by
// a call.  In a handler the call has to say which one it belongs to: without
// that WinEHPrepare takes it for impossible, and what follows for unreachable.

struct S { S(); int x; };
extern thread_local S s;
void may_throw();

int in_a_handler() {
  try { may_throw(); } catch (int) { return s.x; }
  return 0;
}

// CHECK-LABEL: define {{.*}}@_Z12in_a_handlerv
// CHECK:       [[PAD:%.*]] = catchpad within
// CHECK:       call {{.*}}ptr @_ZTW1s() {{.*}}[ "funclet"(token [[PAD]]) ]
