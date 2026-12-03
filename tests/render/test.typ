// The links in the bibliography point at the resolver and show the URN.
#import "/lib.typ": *

#let bib = (
  "@book{a, author = {A, A}, title = {One}, publisher = {P}, year = {2001}, urn = {URN:NBN:fi:a-1}}\n"
    + "@book{b, author = {B, B}, title = {Two}, publisher = {P}, year = {2002},\n"
    + "  url = {http://urn.fi/URN:NBN:fi:b-2}}\n"
    + "@book{c, author = {C, C}, title = {Three}, publisher = {P}, year = {2003},\n"
    + "  url = {https://example.com/c}}\n"
)

@a @b @c

#urn-bibliography(bib, style: "apa", title: [Sources])

A link with its own text keeps it: #link("https://urn.fi/URN:NBN:fi:d-4")[my thesis].

// Links are only locatable from Typst 0.14.
#context if sys.version >= version(0, 14, 0) {
  let links = query(link)
  let dests = links.map(l => l.dest)
  let shown = links.map(l => l.body.text)
  assert("https://urn.fi/URN:NBN:fi:a-1" in dests, message: "urn field becomes a link")
  assert("http://urn.fi/URN:NBN:fi:b-2" in dests, message: "resolver url keeps its target")
  assert("https://example.com/c" in dests, message: "other links are untouched")
  assert(
    "URN:NBN:fi:a-1" in shown and "URN:NBN:fi:b-2" in shown,
    message: "resolver links show the URN",
  )
  assert("https://example.com/c" in shown, message: "other links show their URL")
  assert("my thesis" in shown, message: "a link with its own text keeps it")
  assert(
    query(heading).any(h => h.body == [Sources]),
    message: "bibliography arguments reach the bibliography",
  )
}
