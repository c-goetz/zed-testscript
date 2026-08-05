# Testscript

Language support for [testscript](https://pkg.go.dev/github.com/rogpeppe/go-internal/testscript) files in Zed.

## Included support

- Tree-sitter parsing via [`c-goetz/tree-sitter-testscript`](https://github.com/c-goetz/tree-sitter-testscript)
- Syntax highlighting
- Outline entries for phase headings and txtar workspace files
- Language injection for files, taken from https://github.com/FollowTheProcess/zed-txtar, MIT licensed

Files ending in `.testscript` are recognized automatically.

## Running testscript files

A testscript file needs its project's test harness to run, so the extension
marks each file as a runnable with the `testscript-run` tag but deliberately
does not assume a command. Bind that tag to a project-specific task in
`.zed/tasks.json` (or to your global `tasks.json`):

```json
[
  {
    "label": "Run testscript $ZED_STEM",
    "command": "go",
    "args": [
      "test",
      "path/to/go-file-with-main-test.go",
      "-run",
      "FuncNameOfTest/$ZED_STEM"
    ],
    "tags": ["testscript-run"],
    "save": "current"
  }
]
```

`$ZED_STEM` is the open testscript filename without its `.testscript` suffix.
Workspace tasks take precedence over global tasks, so the same tag can be
configured differently for each project.

## Development

Install this directory with Zed's **Install Dev Extension** command, then open
`testdata/sample.testscript` to check the language features.
