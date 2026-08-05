# Zed Extension Development Guide

This repository is intended for a Zed extension. Follow the current Zed extension documentation when adding or changing functionality:
<https://zed.dev/docs/extensions>

## Core requirements

- Keep `extension.toml` at the extension root. Use a stable, unique `id`; it cannot change after publication.
- The manifest must include `id`, `name`, `version`, `schema_version = 1`, `authors`, `description`, and `repository`.
- Keep the manifest version and the registry version in sync when publishing.
- Add a root `LICENSE`/`LICENCE` file using a Zed-accepted license before submitting to the registry.
- Do not put `zed`, `Zed`, or `extension` in the extension ID or name. Use a descriptive ID; feature-specific IDs normally use an appropriate suffix (for example, `-theme` or `-snippets`).
- Include only runtime-required resources. Do not bundle language, debugger, or MCP server binaries: find them in the user's environment or download them through the Extension API.
- Publish themes and icon themes as distinct extensions, not as a side feature of another extension.

## Choose the smallest implementation

Most extension types require no Rust. Use static resources where sufficient:

```text
extension.toml
languages/<language>/config.toml        # language metadata and queries
languages/<language>/*.scm              # optional Tree-sitter queries
themes/<theme>.json                     # theme family files
icon_themes/<theme>.json + icons/       # icon themes and assets
snippets/<language>.json                # snippets
```

Use Rust only for procedural extensions, including language servers, debugger adapters/locators, and MCP servers. Rust extensions compile to WASM (`wasm32-wasip2`), use a `cdylib`, implement `zed_extension_api::Extension`, and call `zed::register_extension!(Type)`.

- Depend on the latest compatible `zed_extension_api`; check its Zed compatibility before upgrading.
- Do not rely on host-style `cfg` behavior or `std::env::var` in WASM. Use `zed_extension_api::current_platform`, `Worktree` APIs, and Extension API methods to inspect the environment and locate binaries.
- Never read or modify environment outside Zed-designated locations. For user configuration, expose instructions/configuration through the relevant API instead.

## Capabilities and external tools

Only request the least capability needed. Zed users may restrict these through `granted_extension_capabilities`:

- `process:exec`: command plus allowed argument patterns.
- `download_file`: host plus allowed path patterns.
- `npm:install`: package name.

When adding a download, npm install, or subprocess, ensure the extension remains functional with the corresponding capability constrained or denied, with a useful error. Cache downloads and avoid checking for updates on every invocation.

## Feature-specific conventions

### Languages

- Define each language at `languages/<language>/config.toml`; `name` and `grammar` are required. Register its grammar in `[grammars.<id>]` with a pinned repository revision.
- Register language servers in `[language_servers.<id>]`; the listed language names must exactly match `config.toml`. Implement `language_server_command` for the server command, arguments, and environment.
- Keep Tree-sitter queries focused and valid: `highlights.scm`, `brackets.scm`, `outline.scm`, `indents.scm`, `injections.scm`, `overrides.scm`, `textobjects.scm`, `redactions.scm`, and `runnables.scm` are optional feature files.
- For nonstandard LSP semantic token types, place `semantic_token_rules.json` beside `config.toml`. Extension rules are defaults; user rules take precedence.

### Tree-sitter queries

Place language query files beside `config.toml` in `languages/<language>/`. Query node names must match the pinned grammar revision. Prefer named grammar nodes and small, readable patterns; comment non-obvious grammar workarounds. Do not add a query file unless it enables a specific Zed feature, and validate its patterns against representative source files, including malformed or incomplete code.

- `highlights.scm` assigns standard theme captures such as `@keyword`, `@function`, `@type`, `@string`, `@comment`, and `@variable`. Use the most specific supported capture that accurately describes the syntax. A node may have fallback captures: Zed resolves captures right-to-left, so `(type_identifier) @type @variable` prefers `@variable` and falls back to `@type` when the active theme does not style `@variable`.
- `brackets.scm` declares pairs with `@open` and `@close`, for example `("[" @open "]" @close)`. Add `(#set! rainbow.exclude)` to a pair when it should match but must not receive rainbow-bracket coloring.
- `outline.scm` needs an `@item` for the complete outline entry and an `@name` for its display name. Use `@context`, `@context.extra`, and `@annotation` only for relevant enclosing context, supplementary detail, and documentation/decorators respectively.
- `indents.scm` marks an indenting construct with `@indent` and its terminating token with `@end`. Match the complete construct so Zed can correctly indent while users type incomplete code.
- `injections.scm` marks embedded text as `@injection.content` and identifies its language with `@injection.language`; use `#set! injection.language` when the embedded language is fixed. Ensure the injected language name is one Zed can resolve.
- `overrides.scm` defines scopes consumed by `[overrides.<scope>]` in `config.toml`, such as a `@string` capture paired with `[overrides.string]`. Ranges are exclusive by default; use captures such as `@comment.inclusive` when delimiters or a line-comment newline must be included.
- `textobjects.scm` supports Vim motions and text objects. Define `@function.around`/`@function.inside`, `@class.around`/`@class.inside`, and `@comment.around`/`@comment.inside` only for meaningful language constructs. Avoid treating anonymous closures as top-level functions where the grammar permits distinguishing them.
- `redactions.scm` captures sensitive syntax nodes with `@redact`, which Zed hides while sharing or collaborating. Capture values rather than surrounding structure whenever possible to preserve useful context.
- `runnables.scm` puts the editor run control at `@run`. Additional non-underscore captures become `ZED_CUSTOM_…` environment variables for the task; prefix internal matching captures with `_` so they are not exposed. Keep detection specific enough that unrelated code does not gain a run action.

Keep query captures semantically stable: theme authors, settings, tasks, and editor features depend on them. When changing a grammar revision or query, manually check highlighting, matching brackets, outline entries, indentation, embedded-language parsing, Vim text objects, collaboration redaction, and runnable detection as applicable.

### Debuggers

- Register every adapter in `[debug_adapters.<id>]` and provide its required configuration schema (the default path is `debug_adapter_schemas/<id>.json`).
- Implement `get_dap_binary` and `dap_request_kind`; also implement `dap_config_to_scenario` when supporting the New Process UI.
- Register locators in `[debug_locators.<id>]`. Make `dap_locator_create_scenario` reject unrelated tasks quickly; use `run_dap_locator` only when a build output must be determined after the build.

### MCP servers

- Register servers in `[context_servers.<id>]` and implement `context_server_command`.
- MCP server extensions are being deprecated in favor of the official MCP registry. Publish there as well; prefer native Zed configuration for remote servers.

### Themes, icons, and snippets

- Theme JSON must validate against `https://zed.dev/schema/themes/v0.2.0.json`.
- Icon theme JSON must validate against `https://zed.dev/schema/icon_themes/v0.3.0.json`; icon paths are relative to the extension root.
- Register snippet files with `snippets = [...]` in `extension.toml`. Use lowercase language names for language-specific files and `snippets.json` for global snippets.

## Local development and release

- Install and exercise the extension locally via **Install Dev Extension** (or `zed: install dev extension`) before publishing. This overrides any installed registry version.
- Install Rust with rustup. Zed installs the WASM target automatically with rustup; other Rust installations must provide `wasm32-wasip2`. Grammar builds require wasi-sdk; set `WASI_SDK_PATH` only when using an existing installation.
- Diagnose failures in `Zed.log` (`zed: open log`). For Rust `println!`/`dbg!` output, launch Zed with `zed --foreground`.
- To publish, submit a PR to `zed-industries/extensions`: add this public repository as an HTTPS submodule under `extensions/<id>`, add/update its top-level `extensions.toml` entry, and run `pnpm sort-extensions`. The submodule commit must be on a branch, not detached.
