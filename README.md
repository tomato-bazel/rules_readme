<!-- Generated from //docs:README.md.tmpl. Edit that file, then: bazel run //docs:module_readme.write -->
# rules_readme

README-shaped sugar over [`rules_markdown`](https://github.com/tomato-bazel/rules_markdown). Compose a
templated README from per-section `markdown_fragment` targets and materialize it
into the source tree, with a drift gate — the dominant docs use case in one rule.

## Install

Add the registry to `.bazelrc`. Bazel asks registries in order, so keep it first:

```
common --registry=https://registry.tbzl.dev/
common --registry=https://bcr.bazel.build/
```

Then in `MODULE.bazel`:

```starlark
bazel_dep(name = "rules_readme", version = "0.0.4")
```

## Usage

```starlark
load("@rules_readme//readme:defs.bzl", "readme", "markdown_fragment")

markdown_fragment(name = "overview", src = "overview.md", title = "Overview", weight = 0)
markdown_fragment(name = "repos",    src = "repos.md",    title = "Repositories", weight = 10)

readme(
    name = "readme_doc",
    template = "README.md.tmpl",        # has the TOC and FRAGMENTS marker comments
    fragments = [":overview", ":repos"],
    # write_to defaults to "README.md" -> creates readme_doc.write + readme_doc.write_test
)
```

```sh
bazel run  //:readme_doc.write        # regenerate README.md in the tree
bazel test //:readme_doc.write_test   # CI drift gate
```

`readme()` is the dominant-case macro; reach for `markdown_document`
(re-exported here, and in `rules_markdown`) when you want a non-README doc or to
opt out of materialization (`write_to = None`). Deep links, TOC, and the
fragment model are all `rules_markdown` — see its
[README](https://github.com/tomato-bazel/rules_markdown#readme).

## A module's own README

`module_readme()` is for the README of a repository that publishes a Bazel
module. It writes the install section from `MODULE.bazel`, so the version it
shows is the module's own, and a version bump fails the test until the README is
written again. `api_docs()` generates the reference pages it links to.

```starlark
# docs/BUILD.bazel
load("@rules_readme//readme:module.bzl", "api_docs", "module_readme")

api_docs(
    name = "update",
    docs = {"defs.md": ["//foo:defs.bzl", "//foo:defs_bzl"]},
)

module_readme(
    name = "module_readme",
    api = {"defs.md": "`foo_library` and `foo_test`"},
    template = "README.md.tmpl",
)
```

Put the prose in `docs/README.md.tmpl`. Two HTML comments mark where the
generated parts go: `FRAGMENTS:install` and `FRAGMENTS:api`, each between `<!-- `
and ` -->`. Add `exports_files(["README.md"])` to the root `BUILD.bazel`. Then:

```sh
bazel run  //docs:update                    # reference pages
bazel run  //docs:module_readme.write       # README.md
bazel test //docs/...                       # fails when either is out of date
```

Depend on rules_readme with `dev_dependency = True` for this: the targets live
in `//docs`, so nobody who uses your module loads them. This README is generated
the same way.

## Reference

- [`defs.md`](docs/defs.md): `readme()` and the re-exported `markdown_fragment` and `markdown_document`
- [`module.md`](docs/module.md): `module_readme()` and `api_docs()`

Changes are in the [CHANGELOG](CHANGELOG.md).
