; Script structure
(phase_heading) @keyword
(phase_text) @keyword
(comment) @comment
(condition_prefix) @string.special
(negation) @operator

; Commands and arguments
(simple_command_line
  command: (word) @function)

(conditional_command_line
  command: (word) @function)

(quoted_string) @string

; txtar workspace entries
(file_marker
  (marker_start) @punctuation.delimiter
  (filename) @string.special
  (marker_end) @punctuation.delimiter)
