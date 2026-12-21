; Copy of nvim-treesitter-context's tsx query, changed so a class method shows
; its full multi-line signature instead of only its first line.

(if_statement
  consequence: (_) @context.end) @context

[
  (call_expression)
  (class_declaration)
  (else_clause)
  (expression_statement)
  (for_statement)
  (for_in_statement)
  (interface_declaration)
  (jsx_element)
  (jsx_self_closing_element)
  (lexical_declaration)
  (object)
  (pair)
  (while_statement)
  (switch_statement)
  (switch_case)
] @context

(arrow_function
  body: (_
    (_) @context.end)) @context

(function_declaration
  body: (_
    (_) @context.end)) @context

(generator_function_declaration
  body: (_
    (_) @context.end)) @context

(method_definition
  body: (_
    (_) @context.end)) @context
