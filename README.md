# urnest

urnest links `urn` fields in Typst bibliographies. A BibTeX entry with a `URN:NBN` identifier gets a link to the
national resolver of its country, and the link shows the URN instead of a long URL. It follows
[sphinxcontrib-bibtex-urn](https://github.com/nikosavola/sphinxcontrib-bibtex-urn), which does the same for Sphinx.

![A bibliography where each entry ends in a linked URN](example/example.png)

## Usage

Typst's bibliography engine ignores a `urn` field. `urn-bibliography` rewrites each `urn` into a `url` before the engine
reads it. A package cannot read your files, so pass the BibTeX text with `read`:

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
  identifier. A `urn` that holds an http(s) address becomes the `url` as it is.
- The link goes to the resolver of the URN's country. Other National Bibliography Numbers (NBNs) go to
  [nbn-resolving.org](https://nbn-resolving.org/).
- Links to these resolvers show the URN, including a `url` field you wrote yourself. A link with its own text keeps it.
- The `URN:NBN` prefix and the country code are case-insensitive.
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
| Norway         | [urn.nb.no](https://urn.nb.no/)                                   |
| Slovenia       | [nbn.si](https://nbn.si/)                                         |
| Sweden         | [urn.kb.se](https://urn.kb.se/)                                   |

## Limits

- Most citation styles print a `doi` where they would print a link, so an entry with a DOI and a URN shows only the DOI.
  Vancouver and council-of-science-editors show both.
- Styles that never print links also hide the URN. In Typst 0.15.1 the built-in `american-physics-society`,
  `american-institute-of-physics`, `nature` and `springer-basic` do this, and IEEE, APA, Chicago, Harvard, MLA and
  Vancouver show the URN.
- urnest reads BibTeX text. It does not rewrite Hayagriva YAML files.
- Only NBNs are linked. Their country code is the two-letter code of RFC 8458, and a sub-namespace such as `fi-fe2020`
  counts as Finland.
- It finds entries with regular expressions, by `@type{` at the start of a line. A `urn = {...}` written inside another
  field's text, for example in an abstract, would be rewritten too. Braces nest up to three levels. String macros and
  `#` concatenations are not expanded. Only the first `urn` field of an entry is used.

## Reference

- `urn-bibliography(sources, ..args)`: a `bibliography` for BibTeX text, or for an array of texts.
- `urn-links`: `#show: urn-links` shows each link to a resolver as its URN. `urn-bibliography` applies it to its own
  bibliography.
- `urn-bibtex(text)`: the BibTeX text with each `urn` field rewritten into a `url` field.

## Development

The package needs Typst 0.13 or newer. The repository has CONTRIBUTING.md with the checks and the release steps.

## License

Apache-2.0, see [LICENSE](LICENSE).
