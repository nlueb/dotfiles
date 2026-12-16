; inherits: c

[
  (class_specifier)
  (namespace_definition !name)
] @fold

((namespace_definition
   name: (namespace_identifier) @_name) @fold
 (#eq? @_name "detail"))
