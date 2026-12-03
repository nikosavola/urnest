# Contributing

urnest does one thing, so changes stay small. Please open an issue before you add a feature.

## Checks

`just` lists the recipes.

- `just test` runs the tests with [Tytanic](https://typst-community.github.io/tytanic/) (`tt`), then checks the text of
  a rendered PDF with `pdftotext` from poppler.
- `just soak` runs the property tests on random seeds. It needs only `typst`.
- `just package` assembles the bundle that Typst Universe serves and compiles a document against it.
- `just package-check` runs `typst-package-check` on that bundle, the linter Universe applies to submissions. It needs
  Docker.
- `just fmt` formats the Typst sources with typstyle at a line width of 100.
- `prek run --files <files>` runs the same hooks as CI.

CI runs the tests on Typst 0.13.0, the minimum in `typst.toml`, and on a recent release. Each Tytanic release runs the
Typst version it is built on, so CI pairs Tytanic 0.2.2 with Typst 0.13.0 and Tytanic 0.4.1 with Typst 0.15.1. Check a
change against 0.13.0 when it uses a new Typst feature. The weekly run also runs `just soak`.

## Tests

Each directory in `tests/` with a `test.typ` is one Tytanic test, and the compile fails if an assertion fails.

- `unit` and `render` check chosen cases. `errors` uses `catch`, which only Tytanic provides, to check the messages.
- The `props-` tests state a property and check it on generated input. `tests/support/gen.typ` has the seeded generator
  and `bib-gen.typ` the BibTeX generators. A failure prints the seed, the case and the input, and
  `typst compile --root . --input seed=<seed> --input cases=<n> tests/<name>/test.typ` repeats it. Typst has no
  property-testing library and no shrinking, so the size of the input grows with the case number, which keeps the first
  failure small.
- `props-render` lists links with `query`, which Typst offers from 0.14, so older versions only check that it compiles.
- When you fix a bug, add the input that showed it to `unit`.

## Comments and prose

Comments say why the code does something, not what it does. Documentation uses plain words, the active voice and the
same term for the same thing.

## Releasing

Typst Universe never changes a published version, so check the README and the manifest first.

1. Set the new version in `typst.toml`, in the README import and in a changelog heading. The `check-version` hook
   compares the three.
1. Run `just test` and `just package-check`.
1. Tag the commit `v<version>` and create a GitHub release from the changelog section.
1. Fork [typst/packages](https://github.com/typst/packages), copy `build/packages/preview/urnest/<version>/` to
   `packages/preview/urnest/<version>/`, and open a pull request titled `urnest:<version>`.
