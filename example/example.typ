// Renders example/example.png for the README: `just example`.
#import "/lib.typ": urn-bibliography

#set page(width: 14cm, height: auto, margin: 1cm)
#set text(size: 10pt)
#show link: set text(fill: rgb("#1a5fb4"))

A thesis with a Finnish URN @savola2023, a German book @example23 and a plain `url` that already
points at a resolver @sample21.

#urn-bibliography(read("refs.bib"), title: none)
