# Contributing

urnest does one thing, so changes stay small. Please open an issue before you add a feature.

## Checks

`just` lists the recipes.

- `just test` runs the unit tests, compiles the documents in `tests/errors/`, which must fail with the message named in
  their first line, and checks the text of a rendered PDF with `pdftotext` from poppler.
- `just package` assembles the bundle that Typst Universe serves and compiles a document against it.
- `just package-check` runs `typst-package-check` on that bundle, the linter Universe applies to submissions. It needs
  Docker.
- `just fmt` formats the Typst sources with typstyle at a line width of 100.
- `prek run --files <files>` runs the same hooks as CI.

CI runs the tests on Typst 0.13.0, the minimum in `typst.toml`, and on a recent release. Check a change against 0.13.0
when it uses a new Typst feature.

## Comments and prose

Comments say why the code does something, not what it does. Documentation uses plain words, the active voice and the
same term for the same thing.

## Releasing

Typst Universe never changes a published version, so check the README and the manifest first.

1. Set the new version in `typst.toml`, in the README import and in a changelog heading. The `check-version` hook
   compares the three.
1. Run `just test` and `just package-check`.
1. Tag the commit `v<version>`.
1. Fork [typst/packages](https://github.com/typst/packages), copy `build/packages/preview/urnest/<version>/` to
   `packages/preview/urnest/<version>/`, and open a pull request titled `urnest:<version>`.
