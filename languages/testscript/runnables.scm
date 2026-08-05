; Testscript files are executed by the host project's test harness. The task
; tagged `testscript-run` is intentionally user/project configured because the
; harness, package, and enclosing test function are project-specific.
; A runnable must have a concrete line range: capturing the complete root node
; does not provide a reliable gutter location. Anchor the single file-level
; runnable to its first named node instead.
(
  (source_file
    . (_) @run)
  (#set! tag testscript-run)
)
