// A malformed identifier stops the build with a message that names the entry. `catch` comes from
// Tytanic, so `typst compile` alone cannot run this file.
#import "/lib.typ": urn-bibliography, urn-bibtex

#let fails(body, message) = {
  let got = catch(body)
  assert(got != none, message: "did not fail, expected: " + message)
  assert(got.contains(message), message: "expected: " + message + "\ngot: " + got)
}

#fails(
  () => urn-bibtex("@book{bad, title = {T}, urn = {URN:NBN:fi:aalto 123}}"),
  "entry bad: urn \"URN:NBN:fi:aalto 123\" is not a well-formed NBN",
)
#fails(
  () => urn-bibtex("@book{k0, urn = {URN:NBN:fi:x-1}}\n@book{k1, urn = {URN:NBN:fi:}}"),
  "entry k1: urn \"URN:NBN:fi:\" is not a well-formed NBN",
)
#fails(
  () => urn-bibtex("@book{first, urn = {URN:NBN:fi:x-1}}\n  @book{second, urn = {URN:NBN:fi:}}"),
  "entry second: urn \"URN:NBN:fi:\" is not a well-formed NBN",
)
#fails(
  () => urn-bibtex("@book{k, urn = {hello}}"),
  "entry k: urn \"hello\" is not a well-formed NBN",
)
#fails(() => urn-bibliography("refs.bib"), "takes the BibTeX text")
