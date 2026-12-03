// Unit tests. A failing assertion stops the compile, so `just test` fails.
#import "/lib.typ": *
#import "/src/urn.typ": nbn-resolvers, urn-of-link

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
  "https://www.nb.no/idtjeneste/search.jsf?urn=URN:NBN:no-12345",
)
#assert.eq(resolve-urn("https://example.com/x"), "https://example.com/x")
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
  urn-of-link("https://www.nb.no/idtjeneste/search.jsf?urn=URN:NBN:no-12345"),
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
#assert(
  urn-bibtex(
    "@book{k,\n  url = {https://example.com/a.pdf},\n  urn = {URN:NBN:se:b-2}\n}",
  ).contains(
    "url = {https://urn.kb.se/URN:NBN:se:b-2}",
  ),
)
#assert(
  not urn-bibtex(
    "@book{k,\n  url = {https://example.com/a.pdf},\n  urn = {URN:NBN:se:b-2}\n}",
  ).contains("example.com"),
)
#assert(
  not urn-bibtex(
    "@book{k,\n  url = {https://urn.fi/URN:NBN:fi:a-1},\n  urn = {URN:NBN:fi:a-1}\n}",
  ).contains("url = {https://urn.fi/URN:NBN:fi:a-1},"),
)

// Left alone
#let untouched = (
  "@book{k, title = {No urn}, url = {https://example.com}}",
  "@book{k,\n  % urn = {URN:NBN:fi:commented-1},\n  title = {T}\n}",
  "@book{k, urn = {urn:isbn:0451450523}, url = {https://example.com}}",
  "@book{k, title = {The turn of the screw}, author = {Author, Some Urn}}",
)
#for entry in untouched { assert.eq(urn-bibtex(entry), entry) }

// Only the entry with a urn changes, and entries stay in order
#let two = "@book{a, urn = {URN:NBN:fi:a-1}}\n@book{b, url = {https://example.com}}\n"
#assert.eq(
  urn-bibtex(two),
  "@book{a, url = {https://urn.fi/URN:NBN:fi:a-1}}\n@book{b, url = {https://example.com}}\n",
)
#assert.eq(urn-bibtex(bytes(two)), urn-bibtex(two))
#assert.eq(urn-bibtex(urn-bibtex(two)), urn-bibtex(two))
#assert(
  urn-bibtex("@book{k,\r\n  urn = {URN:NBN:fi:a-1}\r\n}").contains(
    "url = {https://urn.fi/URN:NBN:fi:a-1}",
  ),
)
#assert.eq(urn-bibtex("@book{k, urn = {}}"), "@book{k, urn = {}}")

Tests passed.
