# Still Todo

The current engine renders `.cargo/config.toml`. Other template files use more of the somni template language and will fail or render wrong text.

The template is at `junk/esp-generate/template/`. The repo has `template/`, not `templates/`. `.template/module.yaml` lists options, not files.

## Current gaps

### 1. Indented directives and text prefixes

Our scanner only checks `#%` and `#+` at column 0. Somni allows leading whitespace before the prefix.

Somni also removes the leading whitespace with the `#+` prefix. Only spaces after the prefix stay in the output.

Affected files: `Cargo.toml`, `build.rs`, `diagram.json`, `.nvim.lua`, `.vscode/*.json`, `.zed/settings.json`, `.template/partials/*.rs`.

### 2. One comment prefix does not fit every file

Somni infers the marker from the file:

- `#%` and `#+` for TOML, YAML, and Markdown.
- `//%` and `//+` for Rust and JSON.
- `--%` and `--+` for Lua.

Our engine always uses the TOML syntax unless the caller builds another `TemplateSyntax`.

Affected files: `.nvim.lua` uses `--%`; `build.rs`, `.vscode/*.json`, `.zed/settings.json`, `src/bin/main.rs`, and the partials use `//%`.

### 3. Front matter can change the interpolation delimiters

`.github/workflows/rust_ci.yml` starts with:

```text
---
expr: <% %>
---
```

Somni removes the front matter and uses `<% ... %>` for interpolations.

Our engine has no front matter handling and always uses `{{ ... }}`.

Result: `${{ secrets.GITHUB_TOKEN }}` and `${{ matrix.action.command }}` fail as expressions. `<% chip.rust_target %>` and `<% chip.name %>` stay literal.

### 4. The expression language is too small

Template files use:

- Boolean operators: `||`, `&&`, `!`.
- Parentheses: `option("log") || option("esp-backtrace")` and `!option("probe-rs") && (...)`.
- Comparisons: `chip.name == "esp32"`.
- More functions: `group_selected("panic-handler")`.
- Bare values: `project_name`, `rust_toolchain`, `esp_hal_version_full`, `reserved_gpio_code`, `coding_agent_guidance_file`.
- More chip fields: `chip.soc_has_usb_device`.

Our parser only handles dot paths and `option("...")`. Our evaluator only knows `option` and four chip fields.

### 5. `#%endif` with a trailing label is rejected

Some files use `#%endif defmt`, `#%endif alloc`, `#%endif probe-rs`, and `#%endif wifi || ble-trouble`.

Our parser only accepts exact `endif` and `else`, so these fail with `UnknownDirective`.

### 6. Include directives are missing

`src/bin/main.rs` and `tests/hello_test.rs` use `//%include "..."` to pick a partial from `.template/partials/`.

Our parser has no include node, loader, or partial rendering. The partials also use indented directives and the larger expression language.

## Work items

- [x] Extend the scanner to accept leading whitespace before `block_prefix` and `text_prefix`.
- [x] Match somni text-prefix behavior: drop the indentation before the prefix, keep spaces after it.
- [x] Add tests for indented `#%if`, indented `#+`, and indented `//%` / `--%`.
- [x] Add a helper that picks `TemplateSyntax` from the file path, or let the caller pass syntax per file.
- [x] Add the `//%` / `//+` and `--%` / `--+` syntax configurations.
- [x] Expand the expression AST for `||`, `&&`, `!`, parentheses, and `==` / `!=`.
- [x] Parse and evaluate `group_selected("...")`.
- [x] Add support for bare context values, not only `chip.*`.
- [x] Add a general context value lookup that can return text or boolean values.
- [x] Add the remaining chip fields used by the template, such as `chip.soc_has_usb_device`.
- [x] Allow a label or comment after `endif`.
- [x] Allow labels or comments after other directives if somni accepts them.
- [x] Add an `Include` node and a file loader for `//%include`.
- [x] Add include path safety checks.
- [x] Add tests that render the Rust partials and a full-template test for every non-workflow file that uses `#%`, `//%`, or `--%`.

## Next first step

Start with item 1: accept leading whitespace before directives and strip it with the text prefix. This is needed by most template files, and the change is small.
