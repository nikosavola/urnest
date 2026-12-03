// A malformed NBN in one entry stops the build and names that entry. `catch` comes from Tytanic,
// so `typst compile` alone cannot run this file.
#import "/lib.typ": urn-bibtex
#import "/tests/support/bib-gen.typ": *
#import "/tests/support/gen.typ": *

// A file of valid chunks with one bad entry among them.
#let spoiled(s, size) = {
  let (s, chunks) = bib-file(s, size)
  let (s, bad) = broken(s, size, safe: true)
  let (s, at) = int-in(s, 0, chunks.len())
  chunks.insert(at, (junk: "@book{bad, urn = {" + bad + "}}"))
  (s, (chunks: chunks, bad: bad))
}

#forall("a malformed NBN names its entry", spoiled, case => {
  let message = catch(() => urn-bibtex(join-chunks(case.chunks)))
  expect(
    message != none
      and message.contains("entry bad: urn " + repr(case.bad) + " is not a well-formed NBN"),
    true,
  )
})
