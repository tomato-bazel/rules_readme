<!-- Generated with Stardoc: http://skydoc.bazel.build -->

Docs for a Bazel module: a README that knows its own version, and API reference.

Both macros are for the repository that publishes the module, so depend on
rules_readme as a `dev_dependency` and call them from `//docs`:

```starlark
load("@rules_readme//readme:module.bzl", "api_docs", "module_readme")

api_docs(
    name = "update",
    docs = {
        "defs.md": ["//foo:defs.bzl", "//foo:defs_bzl"],
    },
)

module_readme(
    name = "module_readme",
    api = {"defs.md": "`foo_library` and `foo_test`"},
    template = "README.md.tmpl",
)
```

<a id="api_docs"></a>

## api_docs

<pre>
load("@rules_readme//readme:module.bzl", "api_docs")

api_docs(<a href="#api_docs-name">name</a>, <a href="#api_docs-docs">docs</a>, <a href="#api_docs-kwargs">**kwargs</a>)
</pre>

Generate committed API reference pages from `.bzl` docstrings.

`bazel run` the target to write every page. Each page gets a test that fails
when it no longer matches the docstrings.


**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="api_docs-name"></a>name |  target name, `update` by convention.   |  none |
| <a id="api_docs-docs"></a>docs |  `{page: [bzl_file, bzl_library, ...]}`: the page to write in this package, the `.bzl` file it documents, and the `bzl_library` targets that file needs to load.   |  none |
| <a id="api_docs-kwargs"></a>kwargs |  forwarded (visibility, tags, …).   |  none |


<a id="module_readme"></a>

## module_readme

<pre>
load("@rules_readme//readme:module.bzl", "module_readme")

module_readme(<a href="#module_readme-name">name</a>, <a href="#module_readme-template">template</a>, <a href="#module_readme-setup">setup</a>, <a href="#module_readme-dev_dependency">dev_dependency</a>, <a href="#module_readme-registries">registries</a>, <a href="#module_readme-api">api</a>, <a href="#module_readme-fragments">fragments</a>, <a href="#module_readme-write_to">write_to</a>, <a href="#module_readme-kwargs">**kwargs</a>)
</pre>

Generate a module's README, with install lines that can't go out of date.

The template needs `<!-- FRAGMENTS:install -->` where the install lines go,
and `<!-- FRAGMENTS:api -->` if `api` is set. `<!-- TOC -->` and other slots
work as in `readme()`. Name and version come from the calling module's
`MODULE.bazel`, so a version bump fails `<name>.write_test` until the README
is written again.

Creates `<name>.write` (`bazel run` it to update the README) and
`<name>.write_test` (fails when the README is out of date). The package that
holds `write_to` has to export it: `exports_files(["README.md"])`.

Creates nothing under a build tool that lacks `native.module_version`, such
as Roma 0.1.0-alpha.8, so the package still loads there.


**PARAMETERS**


| Name  | Description | Default Value |
| :------------- | :------------- | :------------- |
| <a id="module_readme-name"></a>name |  target name.   |  none |
| <a id="module_readme-template"></a>template |  the README's prose. Relative links in it are resolved from where the README ends up, not from the template.   |  none |
| <a id="module_readme-setup"></a>setup |  extra `MODULE.bazel` lines to show under the `bazel_dep`, such as `use_extension` and `register_toolchains`.   |  `""` |
| <a id="module_readme-dev_dependency"></a>dev_dependency |  show the `bazel_dep` as a dev dependency.   |  `False` |
| <a id="module_readme-registries"></a>registries |  registry URLs to show, in lookup order.   |  `["https://registry.tbzl.dev/", "https://bcr.bazel.build/"]` |
| <a id="module_readme-api"></a>api |  reference pages in this package to link to, as `{file: description}`.   |  `{}` |
| <a id="module_readme-fragments"></a>fragments |  further `markdown_fragment` targets.   |  `[]` |
| <a id="module_readme-write_to"></a>write_to |  label of the README to write.   |  `"//:README.md"` |
| <a id="module_readme-kwargs"></a>kwargs |  forwarded (visibility, tags, …).   |  none |


