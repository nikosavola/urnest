// SPDX-License-Identifier: Apache-2.0
// Copyright (c) 2026 Niko Savola, https://github.com/nikosavola/urnest
// Typst's bibliography engine drops a BibTeX `urn` field, so `urn-bibliography` rewrites it into a
// `url` that points at a resolver, and `urn-links` shows such links as the URN instead of the URL.

/// National Bibliography Number resolvers by country code. Other NBNs use `general-resolver`.
#let nbn-resolvers = (
  at: "https://resolver.obvsg.at/",
  cz: "https://resolver.nkp.cz/web/",
  fi: "https://urn.fi/",
  hr: "https://urn.nsk.hr/",
  hu: "https://nbn.urn.hu/resolver/",
  it: "https://nbn.depositolegale.it/",
  nl: "https://www.persistent-identifier.nl/",
  no: "https://www.nb.no/idtjeneste/search.jsf?urn=",
  se: "https://urn.kb.se/",
  si: "https://nbn.si/",
)
#let general-resolver = "https://nbn-resolving.org/"

#let https-lower(url) = lower(url.trim()).replace(regex("^http://"), "https://")

#let resolver-prefixes = (general-resolver, ..nbn-resolvers.values()).map(https-lower)

// Name characters of RFC 8141: unreserved, sub-delims, ":", "@", "/" and percent-encoded bytes.
#let nss = "(?:[A-Za-z0-9\\-._~!$&'()*+,;=:@/]|%[0-9A-Fa-f]{2})+"
#let nbn = regex("(?i)^urn:nbn:([a-z]+)[:-]" + nss + "$")

/// The resolver link for a URN such as `URN:NBN:fi:aalto-202305213270`, or `none` when it is not a
/// well-formed NBN. A full http(s) URL is returned as it is.
#let resolve-urn(raw) = {
  let urn = raw.trim()
  if urn.starts-with(regex("(?i)https?://")) { return urn }
  let m = urn.match(nbn)
  if m == none { return none }
  nbn-resolvers.at(lower(m.captures.first()), default: general-resolver) + urn
}

/// The `URN:NBN:..` part of a resolver link, or `none` for any other link.
#let urn-of-link(dest) = {
  if type(dest) != str { return none }
  let url = https-lower(dest)
  if not resolver-prefixes.any(p => url.starts-with(p)) { return none }
  let m = dest.match(regex("(?i)urn:nbn:[^\\s?#&]+"))
  if m == none { none } else { m.text }
}

/// Show links to a URN resolver as the URN itself: `#show: urn-links`.
#let urn-links(body) = {
  show link: it => {
    let urn = urn-of-link(it.dest)
    // The new link matches this rule again, so leave one that already shows the URN.
    if urn == none or (it.body.has("text") and it.body.text == urn) { it } else {
      link(it.dest, urn)
    }
  }
  body
}

// A BibTeX field value: braces (one level of nesting), quotes, or a bare word.
#let field-value = "(\\{(?:[^{}]|\\{[^{}]*\\})*\\}|\"[^\"]*\"|[^,\\s}]+)"

// Matches `name = value,` after a line start, comma or brace. Group 1 is what precedes the name,
// 2 the value and 3 the trailing comma.
#let bib-field(name) = regex(
  "(?im)(^[ \\t]*|[,{][ \\t]*)" + name + "[ \\t]*=[ \\t]*" + field-value + "[ \\t]*(,?)",
)

#let urn-field = bib-field("urn")
#let url-field = bib-field("url")

#let entry-key(entry) = {
  let m = entry.match(regex("^@?\\w+\\s*\\{\\s*([^,\\s]+)\\s*,"))
  if m == none { "?" } else { m.captures.first() }
}

// A well-formed URN in a namespace other than NBN is valid but has no resolver here.
#let is-other-urn(raw) = (
  raw.starts-with(regex("(?i)urn:[a-z0-9][a-z0-9-]{0,30}:."))
    and not raw.starts-with(regex("(?i)urn:nbn:"))
)

#let rewrite-entry(entry) = {
  let m = entry.match(urn-field)
  if m == none { return entry }
  let raw = m.captures.at(1).replace(regex("^[{\"]|[}\"]$"), "").trim()
  if raw == "" { return entry }
  let url = resolve-urn(raw)
  if url == none {
    assert(
      is-other-urn(raw),
      message: "entry " + entry-key(entry) + ": urn " + repr(raw) + " is not a well-formed NBN",
    )
    return entry
  }
  // A URN is the persistent identifier, so it replaces any other link.
  entry
    .replace(url-field, m => m.captures.first())
    .replace(urn-field, m => m.captures.first() + "url = {" + url + "}" + m.captures.last())
}

/// BibTeX text with every `urn` field rewritten into a `url` field.
#let urn-bibtex(bib) = {
  let bib = if type(bib) == bytes { str(bib) } else { bib }
  assert(
    not (bib.trim().ends-with(".bib") and not bib.contains("@")),
    message: "urn-bibliography takes the BibTeX text, as in urn-bibliography(read(\"refs.bib\"))",
  )
  // Entries start with an @ at the beginning of a line.
  bib.split("\n@").map(rewrite-entry).join("\n@")
}

/// Like `bibliography`, but takes BibTeX text, as in `urn-bibliography(read("refs.bib"))`, and
/// understands a `urn` field. Pass an array of texts for several files. Other arguments go to
/// `bibliography`.
#let urn-bibliography(sources, ..args) = {
  let sources = if type(sources) == array { sources } else { (sources,) }
  show: urn-links
  std.bibliography(sources.map(s => bytes(urn-bibtex(s))), ..args)
}
