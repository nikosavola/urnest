// Text that looks like BibTeX but has no `urn` field comes back unchanged.
#import "/lib.typ": urn-bibtex
#import "/tests/support/gen.typ": *

#let tokens = (
  "@",
  "@book",
  "@comment",
  "@string",
  "@preamble",
  "{",
  "}",
  "(",
  ")",
  "\"",
  ",",
  "=",
  " ",
  "\n",
  "\t",
  "\r\n",
  "title",
  "url",
  "key",
  "%",
  "\\",
  "ä",
  "—",
  "日本",
  "x1",
  "{x}",
  "url = {http://a}",
)

#let soup(s, size) = {
  let (s, n) = int-in(s, 0, 12 * size)
  let out = ()
  for _ in range(n) {
    let (s1, token) = pick(s, tokens)
    s = s1
    out.push(token)
  }
  (s, concat(out))
}

#forall("text without a urn field is left alone", soup, text => expect(urn-bibtex(text), text))
