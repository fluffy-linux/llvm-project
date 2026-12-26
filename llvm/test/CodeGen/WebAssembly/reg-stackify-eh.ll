; RUN: llc < %s -asm-verbose=false -wasm-enable-eh -wasm-use-legacy-eh=false -exception-model=wasm -mattr=+exception-handling | FileCheck %s

; A call that throws leaves its block in the middle.  What the handler, or the
; code behind it, reads must have been computed before the call: %next here.

target triple = "wasm32-unknown-unknown"

; CHECK-LABEL: count:
; CHECK:       loop
; CHECK:       i32.add
; CHECK:       local.{{set|tee}} [[NEXT:[0-9]+]]
; CHECK:       call may_throw
; CHECK:       end_loop
; CHECK:       call __cxa_end_catch
; CHECK-NEXT:  local.get [[NEXT]]
; CHECK-NEXT:  end_function
define i32 @count() personality ptr @__gxx_wasm_personality_v0 {
entry:
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %next, %loop ]
  %next = add nuw nsw i32 %i, 1
  invoke void @may_throw(i32 %i)
          to label %loop unwind label %dispatch

dispatch:
  %switch = catchswitch within none [label %handler] unwind to caller

handler:
  %pad = catchpad within %switch [ptr null]
  %exception = tail call ptr @llvm.wasm.get.exception(token %pad)
  %selector = tail call i32 @llvm.wasm.get.ehselector(token %pad)
  %caught = call ptr @__cxa_begin_catch(ptr %exception) [ "funclet"(token %pad) ]
  call void @__cxa_end_catch() [ "funclet"(token %pad) ]
  catchret from %pad to label %done

done:
  ret i32 %next
}

declare void @may_throw(i32)
declare i32 @__gxx_wasm_personality_v0(...)
declare ptr @llvm.wasm.get.exception(token)
declare i32 @llvm.wasm.get.ehselector(token)
declare ptr @__cxa_begin_catch(ptr)
declare void @__cxa_end_catch()
