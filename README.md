# urnest

Link URN identifiers in Typst bibliographies, the way
[sphinxcontrib-bibtex-urn](https://github.com/nikosavola/sphinxcontrib-bibtex-urn) does for Sphinx. A BibTeX entry with
a `urn` field gets a clickable link to the right national resolver, and the link shows the URN instead of a long URL.

![A bibliography where each entry ends in a linked URN](example/example.png)

## Usage

Typst's bibliography engine ignores a BibTeX `urn` field, so `urn-bibliography` rewrites it before the bibliography sees
it. It takes the BibTeX text, which you get with `read` from your own file:

```typst
#import "@preview/urnest:0.1.0": urn-bibliography

A thesis with a Finnish URN @savola2023.

#urn-bibliography(read("refs.bib"))
```

and in `refs.bib`:

```bibtex
@mastersthesis{savola2023,
  author = {Savola, Niko},
  title  = {Design and modelling of long-coherence qubits using energy participation ratios},
  school = {Aalto University},
  year   = {2023},
  urn    = {URN:NBN:fi:aalto-202305213270},
}
```

Other arguments go to `bibliography`, so `urn-bibliography(read("refs.bib"), style: "apa", title: [Sources])` works.
Pass an array of texts to use several files.

## What it does

- An entry's `urn` becomes its `url`, pointing at the resolver of the URN's country. The link is shown as the URN.
- National Bibliography Numbers resolve at:
  - Austria, [resolver.obvsg.at](https://resolver.obvsg.at/)
  - Croatia, [urn.nsk.hr](https://urn.nsk.hr/)
  - Czech Republic, [resolver.nkp.cz](https://resolver.nkp.cz/web/)
  - Finland, [urn.fi](https://urn.fi/)
  - Hungary, [nbn.urn.hu](https://nbn.urn.hu/resolver/)
  - Italy, [nbn.depositolegale.it](https://nbn.depositolegale.it/)
  - Netherlands, [persistent-identifier.nl](https://www.persistent-identifier.nl/)
  - Norway, [nb.no](https://www.nb.no/)
  - Slovenia, [nbn.si](https://nbn.si/)
  - Sweden, [urn.kb.se](https://urn.kb.se/)
- Other `URN:NBN:` identifiers resolve at [nbn-resolving.org](https://nbn-resolving.org/).
- A `url` that already points at one of these resolvers is shown as the URN too, with no `urn` field needed.
- A `urn` field also replaces an existing `url`, since a URN is the persistent identifier.
- The URN prefix is matched without regard to case, as RFC 8141 says.

## Limits

- Only `URN:NBN` identifiers are supported. Other `urn` values are ignored without a warning.
- Typst's bibliography has a single link slot, and most styles print a `doi` instead of it. An entry with both a DOI and
  a URN then shows only the DOI. Vancouver and council-of-science-editors show both.
- Styles that never print links hide the URN too. Of the built-in styles, `american-physics-society`,
  `american-institute-of-physics`, `nature` and `springer-basic` do this. IEEE, APA, Chicago, Harvard, MLA and Vancouver
  show it. This was checked with Typst 0.15.1.
- It reads BibTeX text. Hayagriva YAML files are not rewritten.

## Reference

- `urn-bibliography(sources, ..args)`: a `bibliography` for BibTeX text, or an array of texts.
- `urn-links`: `#show: urn-links` shows any link to a resolver as the URN. `urn-bibliography` already does this inside
  its own bibliography.
- `urn-bibtex(text)`: the BibTeX text with `urn` fields rewritten into `url` fields, for building your own pipeline.
- `resolve-urn(urn)`: the resolver link for a URN, or `none` if it isn't an NBN.
- `urn-of-link(url)`: the URN a resolver link shows, or `none`.
- `nbn-resolvers`: the resolver of each country code.

## Development

`just test` runs the unit tests, `just example` renders the README image, and `just package` assembles the Typst
Universe bundle and compiles a document against it. `just package-check` runs `typst-package-check`, the linter Typst
Universe applies to submissions. The package needs Typst 0.13 or newer.

## License

Apache-2.0, see [LICENSE](LICENSE).
