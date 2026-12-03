// Properties of the BibTeX rewrite, over generated files. The model in `bib-gen.typ` gives the
// text each entry should become.
#import "/lib.typ": urn-bibtex
#import "/tests/support/bib-gen.typ": *
#import "/tests/support/gen.typ": *

#let pieces(text) = text.split("§").map(p => p.trim())

#forall("each entry is rewritten and nothing else changes", bib-file, chunks => {
  let got = pieces(urn-bibtex(join-chunks(chunks)))
  let want = pieces(join-chunks(chunks, answer: true))
  let src = pieces(join-chunks(chunks))
  for (i, c) in chunks.enumerate() {
    let ok = if "junk" in c {
      got.at(i) == src.at(i)
    } else if c.entry.urn == none {
      got.at(i) == src.at(i)
    } else {
      norm(got.at(i)) == norm(want.at(i))
    }
    if not ok { return (chunk: i, got: got.at(i), want: want.at(i), source: src.at(i)) }
  }
  expect(got.len(), want.len())
})

#forall("rewriting twice is the same as once", bib-file, chunks => {
  let once = urn-bibtex(join-chunks(chunks))
  expect(urn-bibtex(once), once)
})

#forall("bytes and text give the same result", bib-file, chunks => {
  let text = join-chunks(chunks)
  expect(urn-bibtex(bytes(text)), urn-bibtex(text))
})

#forall("a URN of another namespace is left alone", other-urn, urn => {
  let text = "@book{k, title = {T}, urn = {" + urn + "}, url = {https://example.com}}"
  expect(urn-bibtex(text), text)
})
