(request
  method: (method)? @context
  url: (target_url) @name) @item

; Recover an implicit GET at EOF when the final newline has not been typed yet.
((document (ERROR) @item @name)
  (#match? @name "^(https?://|\\{\\{)[^\\r\\n]+$"))
