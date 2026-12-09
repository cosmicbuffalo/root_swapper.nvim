# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.1] - 2026-12-09

### Fixed
- Calling `setup()` again with different `root_indicators` now takes effect for directories already visited; before, roots found with the old indicators stayed cached until restart

## [1.0.0] - 2026-12-09

First tagged release.

### Added
- **Automatic root `lcd`**: on `BufEnter`, searches upward from the buffer's directory for a root indicator and runs `:lcd` to the directory containing it (autocommand group `RootSwapper`)
- **oil.nvim support**: in `oil://` buffers the search starts from oil's current directory (`oil.get_current_dir()`), falling back to the path in the buffer name if oil isn't loaded
- **Option** `root_indicators`: file or directory names that mark a project root (default `{ ".git", "Gemfile", "Makefile" }`)
- **Lua API**: `require("root_swapper").setup(opts)` to configure, and `require("root_swapper").swap_root()` to run the root detection for the current buffer on demand
- **lazy.nvim**: works with just `"cosmicbuffalo/root_swapper.nvim"`; pass `opts = { root_indicators = { ... } }` to customize

### Behavior worth knowing
- It is active as soon as the plugin loads: `plugin/root_swapper.lua` calls `setup()` with the defaults, so no `setup()` call or `opts` is needed
- `root_indicators` **replaces** the default list rather than extending it
- The directory is changed with `:lcd`, so it is **window-local** and changes whenever you enter a buffer in a project. Buffers with no name, or with no root indicator above them, leave the window's directory as it was
- The nearest match wins, so `Makefile` in a subdirectory makes that subdirectory the root even inside a git repo
- Detected roots are cached per directory for the session; the cache isn't cleared when `setup()` is called again with different `root_indicators`
