# urnest

urnest adds URN support to Typst bibliographies. A BibTeX entry with a `urn` field gets a link to the right national
resolver, and the link shows the URN instead of a long URL. It does for Typst what
[sphinxcontrib-bibtex-urn](https://github.com/nikosavola/sphinxcontrib-bibtex-urn) does for Sphinx.

![A bibliography where each entry ends in a linked URN](example/example.png)

## Usage

Typst's bibliography engine ignores a `urn` field. `urn-bibliography` rewrites each `urn` into a `url` before the engine
reads the file. It takes the BibTeX text, so read your file with `read`:

```typst
#import "@preview/urnest:0.1.0": urn-bibliography

A thesis with a Finnish URN @savola2023.

#urn-bibliography(read("refs.bib"))
```

The entry in `refs.bib`:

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
Pass an array of texts to combine several files.

## Behavior

- A `urn` field becomes the entry's `url`. It replaces a `url` already in the entry, because the URN is the persistent
  identifier.
- The link goes to the resolver of the URN's country. Other National Bibliography Numbers (NBNs) go to
  [nbn-resolving.org](https://nbn-resolving.org/).
- Links to these resolvers show the URN, including a `url` field you wrote yourself.
- The `URN:NBN` prefix and the country code are case-insensitive, as RFC 8141 requires.
- An NBN that is not well formed stops the build and names the entry:
  `entry savola2023: urn "URN:NBN:fi:aalto 123" is not a well-formed NBN`.
- A well-formed URN in another namespace, such as `urn:isbn:0451450523`, is left alone, and so is an empty `urn`.

| Country        | Resolver                                                          |
| -------------- | ----------------------------------------------------------------- |
| Austria        | [resolver.obvsg.at](https://resolver.obvsg.at/)                   |
| Croatia        | [urn.nsk.hr](https://urn.nsk.hr/)                                 |
| Czech Republic | [resolver.nkp.cz](https://resolver.nkp.cz/web/)                   |
| Finland        | [urn.fi](https://urn.fi/)                                         |
| Hungary        | [nbn.urn.hu](https://nbn.urn.hu/resolver/)                        |
| Italy          | [nbn.depositolegale.it](https://nbn.depositolegale.it/)           |
| Netherlands    | [persistent-identifier.nl](https://www.persistent-identifier.nl/) |
| Norway         | [nb.no](https://www.nb.no/)                                       |
| Slovenia       | [nbn.si](https://nbn.si/)                                         |
| Sweden         | [urn.kb.se](https://urn.kb.se/)                                   |

## Limits

- Typst's bibliography has one link slot, and most styles print a `doi` in its place. An entry with a DOI and a URN then
  shows only the DOI. Vancouver and council-of-science-editors show both.
- Styles that never print links also hide the URN. Among the built-in styles, `american-physics-society`,
  `american-institute-of-physics`, `nature` and `springer-basic` do this. IEEE, APA, Chicago, Harvard, MLA and Vancouver
  show it. I checked this with Typst 0.15.1.
- urnest reads BibTeX text. It does not rewrite Hayagriva YAML files.
- It finds entries by their `@` at the start of a line, with regular expressions. A `urn = {...}` written inside another
  field's text, for example in an abstract, would be rewritten too.

Rewriting a file of 5000 entries (940 KiB) takes about 0.3 seconds on a laptop.

## Reference

- `urn-bibliography(sources, ..args)`: a `bibliography` for BibTeX text, or for an array of texts.
- `urn-links`: `#show: urn-links` shows every link to a resolver as its URN. `urn-bibliography` applies it to its own
  bibliography.
- `urn-bibtex(text)`: the BibTeX text with each `urn` field rewritten into a `url` field.
- `resolve-urn(urn)`: the resolver link for a well-formed NBN, or `none`.

## Development

[CONTRIBUTING.md](CONTRIBUTING.md) describes the checks and the release steps. The package needs Typst 0.13 or newer.

## License

Apache-2.0, see [LICENSE](LICENSE).
