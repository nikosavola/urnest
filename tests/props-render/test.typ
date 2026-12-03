// Every generated URN reaches the page as a link that shows the URN. Typst can list links from
// 0.14, so older versions only check that the bibliography compiles.
#import "/lib.typ": urn-bibliography
#import "/tests/support/bib-gen.typ": *
#import "/tests/support/gen.typ": *

// Typst resolves `.` and `..` segments in a url, as a browser would, so a URN that has them points
// elsewhere on the page. No NBN has such a segment.
#let dot-segment = regex("/(\\.|%2[eE]){1,2}(/|$)")

#let count = calc.min(cases, 40)
#let items = ()
#let bib = ""
#{
  for i in range(count) {
    let (_, u) = nbn(start(seed, i), 1 + calc.div-euclid(i * 8, count))
    if u.nss.contains(dot-segment) { continue }
    bib += (
      "@book{k"
        + str(items.len())
        + ", author = {Savola, Niko}, title = {T"
        + str(i)
        + "}, year = {2001}, urn = {"
        + u.urn
        + "}}\n"
    )
    items.push(u)
  }
}

#for i in range(items.len()) [#cite(label("k" + str(i)))]

#urn-bibliography(bib, style: "ieee")

#context if sys.version >= version(0, 14, 0) {
  let links = query(link)
  let dests = links.map(l => l.dest)
  let shown = links.map(l => l.body.at("text", default: none))
  for (i, u) in items.enumerate() {
    assert(
      u.resolver + u.urn in dests,
      message: "entry "
        + str(i)
        + ": no link to "
        + repr(u.resolver + u.urn)
        + "\nlinks: "
        + repr(dests),
    )
    assert(u.urn in shown, message: "entry " + str(i) + ": no link shows " + repr(u.urn))
  }
}
