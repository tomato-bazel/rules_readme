"""Docs for a Bazel module: a README that knows its own version, and API reference.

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
"""

load("@aspect_bazel_lib//lib:write_source_files.bzl", "write_source_file", "write_source_files")
load("@rules_markdown//markdown:defs.bzl", "markdown_document", "markdown_fragment")
load("@stardoc//stardoc:stardoc.bzl", "stardoc")

_REGISTRIES = [
    "https://registry.tbzl.dev/",
    "https://bcr.bazel.build/",
]

def _code(language, body):
    return "```%s\n%s\n```" % (language, body.strip("\n"))

def _install_markdown(module_name, module_version, registries = _REGISTRIES, dev_dependency = False, setup = ""):
    """The markdown that tells a reader how to depend on a module.

    Args:
      module_name: the module's name.
      module_version: the version to show in `bazel_dep`.
      registries: registry URLs, in lookup order. Empty leaves the `.bazelrc` part out.
      dev_dependency: show the `bazel_dep` as a dev dependency.
      setup: extra `MODULE.bazel` lines shown under the `bazel_dep`.

    Returns:
      The section's body, without a heading.
    """
    dep = 'bazel_dep(name = "%s", version = "%s"%s)' % (
        module_name,
        module_version,
        ", dev_dependency = True" if dev_dependency else "",
    )
    if setup.strip():
        dep += "\n\n" + setup.strip("\n")

    parts = []
    if registries:
        parts += [
            "Add the registry to `.bazelrc`. Bazel asks registries in order, so keep it first:",
            _code("", "\n".join(["common --registry=" + r for r in registries])),
        ]
    parts += ["Then in `MODULE.bazel`:" if registries else "In `MODULE.bazel`:", _code("starlark", dep)]
    return "\n\n".join(parts)

def module_readme(
        name,
        template,
        setup = "",
        dev_dependency = False,
        registries = _REGISTRIES,
        api = {},
        fragments = [],
        write_to = "//:README.md",
        **kwargs):
    """Generate a module's README, with install lines that can't go out of date.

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

    Args:
      name: target name.
      template: the README's prose. Relative links in it are resolved from
        where the README ends up, not from the template.
      setup: extra `MODULE.bazel` lines to show under the `bazel_dep`, such as
        `use_extension` and `register_toolchains`.
      dev_dependency: show the `bazel_dep` as a dev dependency.
      registries: registry URLs to show, in lookup order.
      api: reference pages in this package to link to, as `{file: description}`.
      fragments: further `markdown_fragment` targets.
      write_to: label of the README to write.
      **kwargs: forwarded (visibility, tags, …).
    """

    # Without the version there is no README to compare with. Bazel has both
    # functions, so its tests never take this way out.
    if not (hasattr(native, "module_name") and hasattr(native, "module_version")):
        return

    version = native.module_version()
    if not version:
        fail("module_readme(%s): MODULE.bazel sets no version, so there is none to show." % name)

    markdown_fragment(
        name = name + ".install",
        content = _install_markdown(
            native.module_name(),
            version,
            registries = registries,
            dev_dependency = dev_dependency,
            setup = setup,
        ),
        slot = "install",
    )
    slots = [":%s.install" % name]

    if api:
        package = native.package_name()
        prefix = package + "/" if package else ""
        markdown_fragment(
            name = name + ".api",
            content = "\n".join([
                "- [`%s`](%s)%s" % (page, prefix + page, ": " + about if about else "")
                for page, about in api.items()
            ]),
            slot = "api",
        )
        slots.append(":%s.api" % name)

    markdown_document(
        name = name + ".body",
        fragments = slots + fragments,
        template = template,
        **kwargs
    )

    source = native.package_relative_label(template)
    native.genrule(
        name = name,
        srcs = [":%s.body" % name],
        outs = [name + ".md"],
        cmd = "{ echo '<!-- Generated from //%s:%s. Edit that file, then: bazel run //%s:%s.write -->'; cat $<; } > $@" % (
            source.package,
            source.name,
            native.package_name(),
            name,
        ),
        **kwargs
    )

    # The README is in the root package and this target usually isn't.
    # check_that_out_file_exists only supports a file in the same package.
    write_source_file(
        name = name + ".write",
        check_that_out_file_exists = False,
        diff_test_failure_message = """
%s is generated and does not match its sources.
Edit //%s:%s, not the README itself, then run:

    bazel run {{TARGET}}
""" % (write_to, source.package, source.name),
        in_file = ":" + name,
        out_file = write_to,
        **kwargs
    )

def api_docs(name, docs, **kwargs):
    """Generate committed API reference pages from `.bzl` docstrings.

    `bazel run` the target to write every page. Each page gets a test that fails
    when it no longer matches the docstrings.

    Args:
      name: target name, `update` by convention.
      docs: `{page: [bzl_file, bzl_library, ...]}`: the page to write in this
        package, the `.bzl` file it documents, and the `bzl_library` targets
        that file needs to load.
      **kwargs: forwarded (visibility, tags, …).
    """
    files = {}
    for page, sources in docs.items():
        if len(sources) < 2:
            fail("api_docs(%s): %s needs a .bzl file and at least one bzl_library." % (name, page))
        target = page.removesuffix(".md").replace("/", "_") + "_doc"
        stardoc(
            name = target,
            out = page + ".generated",
            input = sources[0],
            deps = sources[1:],
            **kwargs
        )
        files[page] = ":" + target

    write_source_files(
        name = name,
        files = files,
        **kwargs
    )
