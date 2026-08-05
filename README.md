# Testscript

Language support for [testscript](https://pkg.go.dev/github.com/rogpeppe/go-internal/testscript) files in Zed.

## Included support

- Tree-sitter parsing via [`c-goetz/tree-sitter-testscript`](https://github.com/c-goetz/tree-sitter-testscript)
- Syntax highlighting
- Outline entries for phase headings and txtar workspace files
- Language injection for files, taken from https://github.com/FollowTheProcess/zed-txtar, MIT licensed

Files ending in `.testscript` are recognized automatically.

## Development

Install this directory with Zed's **Install Dev Extension** command, then open
`testdata/sample.testscript` to check the language features.
