; Capture the whole request so its headers and body share the runnable context.
; A request may omit its method, in which case httpyac uses GET.
((request) @run
  (#set! tag "httpyac-request"))

; The pinned grammar puts a final implicit-GET URL without a newline in ERROR.
; Only recover a top-level, single-line URL, never arbitrary incomplete syntax.
((document (ERROR) @run)
  (#match? @run "^(https?://|\\{\\{)[^\\r\\n]+$")
  (#set! tag "httpyac-request"))
