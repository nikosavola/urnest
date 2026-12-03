// Unit tests. A failing assertion stops the compile, so the test fails.
#import "/lib.typ": *
#import "/src/urn.typ": nbn-resolvers, resolve-urn, urn-of-link

#let rewritten(entry) = urn-bibtex(entry).replace(regex("\\s+"), " ")

// Resolvers
#assert.eq(
  resolve-urn("URN:NBN:fi:aalto-202305213270"),
  "https://urn.fi/URN:NBN:fi:aalto-202305213270",
)
#assert.eq(resolve-urn(" urn:nbn:se:kth-123 "), "https://urn.kb.se/urn:nbn:se:kth-123")
#assert.eq(resolve-urn("URN:NBN:fi-fe2020010101"), "https://urn.fi/URN:NBN:fi-fe2020010101")
#assert.eq(resolve-urn("URN:NBN:de:101:1-2023"), "https://nbn-resolving.org/URN:NBN:de:101:1-2023")
#assert.eq(
  resolve-urn("URN:NBN:no-12345"),
  "https://urn.nb.no/URN:NBN:no-12345",
)
#assert.eq(resolve-urn("https://example.com/x"), none)
#assert.eq(resolve-urn("urn:isbn:0451450523"), none)
#assert.eq(resolve-urn("not a urn"), none)
#assert.eq(resolve-urn("URN:NBN:fi:"), none)
#assert.eq(resolve-urn("URN:NBN:fi:aalto 123"), none)
#assert.eq(resolve-urn("URN:NBN:"), none)
#assert.eq(resolve-urn("URN:NBN:fi:a%2Fb"), "https://urn.fi/URN:NBN:fi:a%2Fb")
#assert.eq(resolve-urn("URN:NBN:fi:a%2"), none)
#for (cc, resolver) in nbn-resolvers {
  assert.eq(resolve-urn("URN:NBN:" + cc + ":x-1"), resolver + "URN:NBN:" + cc + ":x-1")
}

// Links shown as URNs
#assert.eq(urn-of-link("https://urn.fi/URN:NBN:fi:aalto-1"), "URN:NBN:fi:aalto-1")
#assert.eq(urn-of-link("http://URN.fi/urn:nbn:fi:aalto-1"), "urn:nbn:fi:aalto-1")
#assert.eq(urn-of-link("https://nbn-resolving.org/URN:NBN:de:101:1-2023"), "URN:NBN:de:101:1-2023")
#assert.eq(
  urn-of-link("https://urn.nb.no/URN:NBN:no-12345"),
  "URN:NBN:no-12345",
)
#assert.eq(urn-of-link("https://example.com/URN:NBN:fi:aalto-1"), none)
#assert.eq(urn-of-link("https://urn.fi/"), none)
#assert.eq(urn-of-link(<label>), none)

// BibTeX rewrite
#assert.eq(
  rewritten("@book{k,\n  title = {T},\n  urn = {URN:NBN:fi:a-1},\n}"),
  "@book{k, title = {T}, url = {https://urn.fi/URN:NBN:fi:a-1}, }",
)
#assert.eq(
  rewritten("@book{k, urn=\"URN:NBN:fi:a-1\"}"),
  "@book{k, url = {https://urn.fi/URN:NBN:fi:a-1}}",
)
#assert.eq(
  rewritten("@book{k,\n  URN = URN:NBN:fi:a-1\n}"),
  "@book{k, url = {https://urn.fi/URN:NBN:fi:a-1} }",
)
#assert.eq(
  rewritten("@book{k,\n  urn =\n    {URN:NBN:fi:a-1}\n}"),
  "@book{k, url = {https://urn.fi/URN:NBN:fi:a-1} }",
)
#assert.eq(
  rewritten("@book{k,\n\turn = {{URN:NBN:fi:a-1}}\n}"),
  "@book{k, url = {https://urn.fi/URN:NBN:fi:a-1} }",
)
#assert.eq(
  rewritten("@book{k, urn = {https://example.com/x}}"),
  "@book{k, url = {https://example.com/x}}",
)

// Hayagriva turns `--` into an en dash, so hyphen runs are kept apart
#assert.eq(
  rewritten("@book{k, urn = {URN:NBN:fi:a--b---c-d}}"),
  "@book{k, url = {https://urn.fi/URN:NBN:fi:a-{}-b-{}-{}-c-d}}",
)

// An existing url is replaced, wherever it sits and however deeply its value is braced
#for (before, after) in (
  (
    "url = {https://example.com/a.pdf}, urn = {URN:NBN:se:b-2}",
    "url = {https://urn.kb.se/URN:NBN:se:b-2}",
  ),
  (
    "urn = {URN:NBN:se:b-2}, url = {https://example.com/a.pdf}",
    "url = {https://urn.kb.se/URN:NBN:se:b-2}, ",
  ),
  (
    "URL = {https://example.com/a.pdf}, urn = {URN:NBN:se:b-2}",
    "url = {https://urn.kb.se/URN:NBN:se:b-2}",
  ),
  (
    "url = {https://e.org/{{a}}/b}, urn = {URN:NBN:fi:a-1}",
    "url = {https://urn.fi/URN:NBN:fi:a-1}",
  ),
  (
    "doi = {10.1/x}, urn = {URN:NBN:fi:a-1}",
    "doi = {10.1/x}, url = {https://urn.fi/URN:NBN:fi:a-1}",
  ),
) {
  assert.eq(rewritten("@book{k, " + before + "}"), "@book{k, " + after + "}")
}

// Each entry gets its own link, however it is laid out
#assert.eq(
  urn-bibtex("@book{a, urn = {URN:NBN:fi:a-1}}\n  @book{b, urn = {URN:NBN:se:b-2}}"),
  "@book{a, url = {https://urn.fi/URN:NBN:fi:a-1}}\n  @book{b, url = {https://urn.kb.se/URN:NBN:se:b-2}}",
)
#assert.eq(
  urn-bibtex("@book{a, url = {https://example.com/a}}\n @book{b, urn = {URN:NBN:fi:b-1}}"),
  "@book{a, url = {https://example.com/a}}\n @book{b, url = {https://urn.fi/URN:NBN:fi:b-1}}",
)
#assert.eq(
  urn-bibtex("@book(a, urn = {URN:NBN:fi:a-1})"),
  "@book(a, url = {https://urn.fi/URN:NBN:fi:a-1})",
)

// Left alone
#let untouched = (
  "@book{k, title = {No urn}, url = {https://example.com}}",
  "@book{k,\n  % urn = {URN:NBN:fi:commented-1},\n  title = {T}\n}",
  "@book{k, urn = {urn:isbn:0451450523}, url = {https://example.com}}",
  "@book{k, saturn = {x}, eprint-urn = {y}}",
  "@comment{k, urn = {hello}}",
  "@string{urn = \"hello\"}",
  "@book{k, urn = {}}",
  "just text, urn = {not an entry}",
)
#for entry in untouched { assert.eq(urn-bibtex(entry), entry) }

// Entries stay in order, with the text around them
#let two = "% header\n@book{a, urn = {URN:NBN:fi:a-1}}\n\n@book{b, url = {https://example.com}}\n"
#assert.eq(
  urn-bibtex(two),
  "% header\n@book{a, url = {https://urn.fi/URN:NBN:fi:a-1}}\n\n@book{b, url = {https://example.com}}\n",
)
#assert.eq(urn-bibtex(bytes(two)), urn-bibtex(two))
#assert.eq(urn-bibtex(urn-bibtex(two)), urn-bibtex(two))
#assert.eq(
  urn-bibtex("@book{k,\r\n  url = {https://example.com},\r\n  urn = {URN:NBN:fi:a-1}\r\n}"),
  "@book{k,\r\n  \r\n  url = {https://urn.fi/URN:NBN:fi:a-1}\r\n}",
)

Tests passed.
