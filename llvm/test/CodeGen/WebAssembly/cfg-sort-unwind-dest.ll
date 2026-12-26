; RUN: llc < %s -asm-verbose=false -verify-machineinstrs -exception-model=wasm -mattr=+exception-handling -wasm-enable-eh -wasm-use-legacy-eh=false | FileCheck %s
; RUN: llc < %s -asm-verbose=false -exception-model=wasm -mattr=+exception-handling -wasm-enable-eh -wasm-use-legacy-eh=false -filetype=obj -o /dev/null

; What the catch does not take goes on to the cleanup.  Both have the same
; predecessor, and in the function's own order the cleanup comes first: so
; nothing but the unwind destination says that the catch's try has to be inside
; the cleanup's.  It was the other way round, and the catch's try_table jumped
; to a block that was not around it.

target triple = "wasm32-unknown-unknown"

; CHECK-LABEL: cleanup_before_catch:
; CHECK:       block exnref
; CHECK:       try_table (catch_all_ref 0)
; CHECK:       try_table (catch __cpp_exception
; CHECK:       call foo
; CHECK:       end_try_table
; CHECK:       call __cxa_begin_catch
; CHECK:       end_try_table
; CHECK:       call bar
; CHECK:       throw_ref
define void @cleanup_before_catch() personality ptr @__gxx_wasm_personality_v0 {
entry:
  invoke void @foo()
          to label %cont unwind label %catch.dispatch

ehcleanup:                                        ; preds = %catch.dispatch
  %0 = cleanuppad within none []
  call void @bar() [ "funclet"(token %0) ]
  cleanupret from %0 unwind to caller

catch.dispatch:                                   ; preds = %entry
  %1 = catchswitch within none [label %catch.start] unwind label %ehcleanup

catch.start:                                      ; preds = %catch.dispatch
  %2 = catchpad within %1 [ptr null]
  %3 = call ptr @llvm.wasm.get.exception(token %2)
  %4 = call i32 @llvm.wasm.get.ehselector(token %2)
  %5 = call ptr @__cxa_begin_catch(ptr %3) #1 [ "funclet"(token %2) ]
  call void @__cxa_end_catch() #1 [ "funclet"(token %2) ]
  catchret from %2 to label %cont

cont:                                             ; preds = %catch.start, %entry
  ret void
}

declare void @foo()
declare void @bar() #1
declare i32 @__gxx_wasm_personality_v0(...)
declare ptr @llvm.wasm.get.exception(token)
declare i32 @llvm.wasm.get.ehselector(token)
declare ptr @__cxa_begin_catch(ptr)
declare void @__cxa_end_catch()

attributes #1 = { nounwind }
