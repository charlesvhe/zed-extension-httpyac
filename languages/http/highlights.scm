; General values precede more specific captures for variables and metadata.
(value) @string
(path) @string
(comment) @comment
(request_separator) @comment

(method) @keyword
(request
  url: (target_url) @link_uri)
((document (ERROR) @link_uri)
  (#match? @link_uri "^(https?://|\\{\\{)[^\\r\\n]+$"))
(http_version) @constant

(header
  name: (header_entity) @property
  ":" @punctuation.delimiter)

(variable_declaration
  "@" @punctuation.special
  name: (identifier) @variable
  "=" @operator)
(variable
  "{{" @punctuation.bracket
  name: (identifier) @variable
  "}}" @punctuation.bracket)

(comment
  "@" @punctuation.special
  name: (identifier) @attribute)
(comment
  "=" @operator)
(comment
  value: (value) @string)
(request_separator
  value: (value) @title)

(status_code) @number
(status_text) @string

(external_body
  "<" @operator)
(pre_request_script
  "<" @operator)
(res_handler_script
  ">" @operator)
(script) @embedded
(script
  "{%" @punctuation.special
  "%}" @punctuation.special)
