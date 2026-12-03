# Changelog

## Unreleased

- Fix a URN with a run of hyphens, such as `a--b`, linking to the wrong address. Hayagriva turned the run into a dash.

## 0.1.1

Documentation only.

- Rewrite the README.
- Show the README example as a vector SVG instead of a PNG.

## 0.1.0

First release.

- `urn-bibliography` reads BibTeX text and links each entry's `urn` field to the resolver of its country.
- `urn-links` shows links to a resolver as the URN, including `url` fields written by hand.
- `urn-bibtex` exposes the rewrite.
- A malformed NBN stops the build and names the entry.
