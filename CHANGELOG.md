# Changelog

All notable changes to `rules_readme`.

## 0.0.6

Fix, no migration needed.

### Fixed

- `module_readme()` no longer breaks packages under Roma, which has no
  `native.module_version` yet: the macro creates no targets there. `api_docs()`
  works in both, and Bazel checks the README as before.

### Changed

- CI uses the shared rules workflow, and the Roma job builds and tests `//...`.

## 0.0.5

Additive, no migration needed.

### Added

- `module_readme()` in `//readme:module.bzl`: a module's README whose install
  section takes the name and version from `MODULE.bazel`. A version bump fails
  its test until the README is written again.
- `api_docs()` in the same file: stardoc reference pages with an update target
  and a test for each page, in place of the block most rules repositories copy.

### Changed

- `stardoc` is no longer a dev dependency, because `api_docs()` runs it.
- CI tests `//...` instead of `//examples/...`, so out-of-date reference pages
  now fail a pull request.

## 0.0.4

### Fixed

- Reject rendered and materialized README paths that differ only by case, with
  an actionable error before macOS or Windows sandbox input staging fails.


## 0.0.3

Additive — no migration needed.

### Added
- Bumps `rules_markdown` to 0.0.3 — named template slots
  (`markdown_fragment(slot = "x")` → `<!-- FRAGMENTS:x -->`) now flow through
  `readme()` / `markdown_fragment`.

## 0.0.2

Additive — no migration needed.

### Added
- Stardoc reference docs (`//docs`, `bazel run //docs:update`) + a `bzl_library`.
- Bumps `rules_markdown` to 0.0.2.

## 0.0.1

Initial release.

### Added
- **`readme`** — a thin façade over `rules_markdown`'s `markdown_document` with
  README defaults: `write_to` defaults to `"README.md"`, so `readme(...)` creates
  `<name>.write` (materialize) + `<name>.write_test` (drift gate) out of the box
  via `write_source_files`. Pass `write_to = None` to opt out.
- Re-exports `markdown_fragment` + `markdown_document` so a consumer can load the
  whole README surface from one place.
