// Generators for NBN identifiers and BibTeX text, with the answer the rewrite should give.
#import "/src/urn.typ": general-resolver, nbn-resolvers
#import "gen.typ": *

#let alnum = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789".clusters()
#let punct = "-._~!$&'()*+,;=:@/".clusters()
#let hex = "0123456789abcdefABCDEF".clusters()
#let letters = "abcdefghijklmnopqrstuvwxyz".clusters()

#let nss-char(s) = {
  let (s, n) = int-in(s, 1, 10)
  if n <= 6 {
    pick(s, alnum)
  } else if n <= 9 {
    pick(s, punct)
  } else {
    let (s, a) = pick(s, hex)
    let (s, b) = pick(s, hex)
    (s, "%" + a + b)
  }
}

// Some identifiers are paths, to give dot segments a chance.
#let nss(s, size) = {
  let (s, path) = chance(s, 10)
  if path {
    let (s, count) = int-in(s, 1, size + 1)
    let segments = ()
    for _ in range(count) {
      let (s1, segment) = pick(s, ("a", "b1", ".", "..", "", "x%2Fy"))
      s = s1
      segments.push(segment)
    }
    return (s, "q" + segments.join("/"))
  }
  let (s, n) = int-in(s, 1, 2 * size + 1)
  let out = ""
  for _ in range(n) {
    let (s2, c) = nss-char(s)
    s = s2
    out += c
  }
  (s, out)
}

// An NBN in its parts, with the resolver link it should get.
#let nbn(s, size) = {
  let (s, prefix) = pick(s, ("URN:NBN:", "urn:nbn:", "Urn:Nbn:", "URN:nbn:"))
  let (s, known) = chance(s, 70)
  let (s, cc) = if known {
    pick(s, nbn-resolvers.keys())
  } else {
    string-from(s, letters, 1, 4)
  }
  let (s, upper-cc) = chance(s, 30)
  let (s, sep) = pick(s, (":", "-"))
  let (s, id) = nss(s, size)
  let shown-cc = if upper-cc { upper(cc) } else { cc }
  (
    s,
    (
      urn: prefix + shown-cc + sep + id,
      resolver: nbn-resolvers.at(cc, default: general-resolver),
      prefix: prefix + shown-cc + sep,
      nss: id,
    ),
  )
}

#let words = ("quantum", "qubits", "Ålesund", "über", "naïve", "日本語", "ratios", "—", "design")

// Text with braces nested up to `depth` levels.
#let group(s, depth) = {
  let (s, n) = int-in(s, 1, 3)
  let parts = ()
  for _ in range(n) {
    let (s1, nest) = chance(s, if depth > 0 { 30 } else { 0 })
    let (s2, inner) = if nest { group(s1, depth - 1) } else { pick(s1, words) }
    s = s2
    parts.push(if nest { "{" + inner + "}" } else { inner })
  }
  (s, parts.join(" "))
}

#let value(s, depth) = {
  let (s, form) = int-in(s, 1, 10)
  let (s, text) = group(s, depth)
  if form <= 7 {
    (s, "{" + text + "}")
  } else if form <= 9 {
    (s, "\"" + text + "\"")
  } else {
    (s, "2001")
  }
}

#let ws = ("", " ", "  ", "\n  ", "\t", " \n\t")
#let seps = (",", ", ", ",\n  ", ",\n\t", " ,\n", ",\n\n  ")
#let urls = (
  "{https://example.com/a}",
  "{http://urn.fi/URN:NBN:fi:old-1}",
  "\"https://e.org/{x}\"",
  "{https://e.org/{{a}}/b}",
)
#let other-names = (
  "title",
  "author",
  "publisher",
  "note",
  "journal",
  "doi",
  "volume",
  "saturn",
  "eprint-urn",
  "baseurl",
)

// A bare value would swallow the `)` that closes a parenthesised entry.
#let urn-value(s, urn, paren) = {
  let bare = not paren and not urn.contains(regex("[,{}\"\\s]"))
  let (s, form) = int-in(s, 1, if bare { 4 } else { 3 })
  let text = (
    "{" + urn + "}",
    "{{" + urn + "}}",
    "\"" + urn + "\"",
    urn,
  ).at(form - 1)
  (s, text)
}

// An entry as a model: the layout, and its fields in order. `kind` is "urn", "url" or "other".
#let entry(s, size) = {
  let (s, indent) = pick(s, ("", "", "", " ", "  ", "\t"))
  let (s, type) = pick(s, ("book", "BOOK", "Article", "misc", "mastersthesis", "online"))
  let (s, paren) = chance(s, 15)
  let (s, key) = string-from(s, alnum + ":-_.".clusters(), 1, 8)
  let (s, nl) = pick(s, ("\n", "\n", "\r\n"))
  let (s, n) = int-in(s, 0, size)
  let fields = ()
  for _ in range(n) {
    let (s1, name) = pick(s, other-names)
    let (s2, v) = value(s1, 3)
    s = s2
    fields.push((kind: "other", name: name, value: v))
  }
  let (s, has-url) = chance(s, 30)
  if has-url {
    let (s1, name) = pick(s, ("url", "URL", "Url"))
    let (s2, v) = pick(s1, urls)
    let (s3, at) = int-in(s2, 0, fields.len())
    s = s3
    fields.insert(at, (kind: "url", name: name, value: v))
  }
  let (s, has-urn) = chance(s, 60)
  let urn = none
  if has-urn {
    let (s1, name) = pick(s, ("urn", "URN", "Urn", "uRn"))
    let (s2, u) = nbn(s1, size)
    let (s3, v) = urn-value(s2, u.urn, paren)
    let (s4, at) = int-in(s3, 0, fields.len())
    s = s4
    fields.insert(at, (kind: "urn", name: name, value: v, resolved: u.resolver + u.urn))
    urn = u
  }
  let gaps = ()
  for _ in fields {
    let (s1, before) = pick(s, ws)
    let (s2, after) = pick(s1, ws)
    let (s3, sep) = pick(s2, seps)
    s = s3
    gaps.push((before, after, sep))
  }
  let (s, trailing) = chance(s, 40)
  let (s, lead) = pick(s, (" ", "\n  ", "\n\t"))
  let (s, tail) = pick(s, ("", "\n", " "))
  let (s, gap) = pick(s, ("", " "))
  (
    s,
    (
      indent: indent,
      type: type,
      open: if paren { "(" } else { "{" },
      close: if paren { ")" } else { "}" },
      gap: gap,
      key: key,
      nl: nl,
      fields: fields,
      gaps: gaps,
      trailing: trailing,
      lead: lead,
      tail: tail,
      urn: urn,
    ),
  )
}

// The entry as BibTeX text. With `answer`, the text the rewrite should give, in a plain layout.
#let render(e, answer: false) = {
  let rewrites = answer and e.urn != none
  let parts = ()
  for (i, f) in e.fields.enumerate() {
    if rewrites and f.kind == "url" { continue }
    let (before, after, sep) = e.gaps.at(i)
    let text = if rewrites and f.kind == "urn" {
      "url = {" + f.resolved + "}"
    } else if answer {
      f.name + " = " + f.value
    } else {
      f.name + before + "=" + after + f.value
    }
    parts.push(text + if answer { ", " } else { sep })
  }
  let body = if parts.len() == 0 {
    e.key
  } else {
    let last = if answer or not e.trailing { parts.pop().trim(regex("[,\\s]+"), at: end) } else {
      parts.pop()
    }
    e.key + "," + e.lead + concat(parts) + last + e.tail
  }
  e.indent + "@" + e.type + e.gap + e.open + body + e.close
}

// BibTeX ignores whitespace and a last comma, and `{}` only separates hyphens in a url, so the
// comparison does too.
#let norm(t) = {
  t
    .replace("{}", "")
    .replace(regex("\\s*[=,]\\s*"), m => m.text.trim())
    .replace(regex("\\s+"), " ")
    .replace(regex(",?\\s*([})])$"), m => m.captures.first())
    .trim()
}

// Text a file may hold besides entries. Rewriting must leave it alone.
#let junk = (
  "% urn = {URN:NBN:fi:commented-1}",
  "@comment{k, urn = {hello}}",
  "@string{urn = \"hello\"}",
  "@preamble{\"urn = {not an entry}\"}",
  "free text without a field",
  "",
)

// A BibTeX file as chunks, either entries or junk. The `§` between them marks where each ends.
#let bib-file(s, size) = {
  let (s, n) = int-in(s, 1, size)
  let chunks = ()
  for _ in range(n) {
    let (s1, is-entry) = chance(s, 75)
    let (s2, chunk) = if is-entry {
      let (s2, e) = entry(s1, size)
      (s2, (entry: e))
    } else {
      let (s2, j) = pick(s1, junk)
      (s2, (junk: j))
    }
    s = s2
    chunks.push(chunk)
  }
  (s, chunks)
}
#let join-chunks(chunks, answer: false) = {
  chunks.map(c => if "entry" in c { render(c.entry, answer: answer) } else { c.junk }).join("\n§\n")
}

// What the NSS grammar leaves out.
#let outside = (" ", "\t", "?", "#", "\"", "{", "}", "<", ">", "\\", "^", "|", "[", "]", "`", "\n")

// A malformed NBN. The characters that would end a BibTeX value can be left out with `safe`.
#let broken(s, size, safe: false) = {
  let (s, u) = nbn(s, size)
  let (s, how) = int-in(s, 1, 4)
  let (s, at) = int-in(s, 0, u.nss.len() - 1)
  let chars = if safe { outside.filter(c => c not in ("{", "}", "\"", "\n")) } else { outside }
  let (s, c) = pick(s, chars)
  let bad = (
    u.prefix + u.nss.slice(0, at) + c + u.nss.slice(at),
    u.prefix + u.nss + "%a",
    u.prefix + u.nss + "%zz",
    u.prefix,
  ).at(how - 1)
  (s, bad)
}

// A valid URN in a namespace other than NBN.
#let other-urn(s, size) = {
  let (s, nid) = string-from(s, letters + "0123456789".clusters(), 2, 8)
  let (s, id) = nss(s, size)
  (s, "urn:" + nid + ":" + id)
}
